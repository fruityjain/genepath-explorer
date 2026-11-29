import csv
from decimal import Decimal, InvalidOperation
from functools import wraps

from django.contrib import messages
from django.contrib.auth import login
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied
from django.core.paginator import Paginator
from django.db import IntegrityError, transaction
from django.db.models import Count, Max, Min, Q
from django.db.models.deletion import ProtectedError
from django.http import HttpResponse, JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.views.decorators.http import require_GET, require_POST

from . import forms as f
from .models import (
    Biospecimen, Condition, Dataset, ExpressionResult, Gene, GenePathway,
    Organism, Pathway, Platform, SavedGeneList, SavedGeneListItem, UserProfile,
)


# ----------------------------------------------------------------- helpers --
def is_curator(user):
    if not user.is_authenticated:
        return False
    if user.is_superuser:
        return True
    profile = getattr(user, "profile", None)
    return bool(profile and profile.role == "curator")


def curator_required(view):
    """Server-side role check: researchers get HTTP 403."""
    @wraps(view)
    @login_required
    def wrapper(request, *args, **kwargs):
        if not is_curator(request.user):
            raise PermissionDenied("Curator access required.")
        return view(request, *args, **kwargs)
    return wrapper


def _dec(value, default=None):
    try:
        return Decimal(value)
    except (InvalidOperation, TypeError):
        return default


def _delete_or_warn(request, obj, label):
    try:
        obj.delete()
        messages.success(request, f"{label} deleted.")
        return True
    except ProtectedError:
        messages.error(request, f"{label} cannot be deleted because other records still depend on it.")
        return False


# -------------------------------------------------------------------- home --
def home(request):
    """Public About / landing page shown before login."""
    stats = {
        "datasets": Dataset.objects.filter(status="published").count(),
        "genes": Gene.objects.count(),
        "measurements": ExpressionResult.objects.count(),
        "pathways": Pathway.objects.count(),
    }
    return render(request, "explorer/home.html", {"stats": stats})


# -------------------------------------------------------------------- auth --
def register(request):
    if request.user.is_authenticated:
        return redirect("dataset_list")
    form = f.RegisterForm(request.POST or None)
    if request.method == "POST" and form.is_valid():
        user = form.save()
        login(request, user)
        messages.success(request, "Welcome! Your researcher account is ready.")
        return redirect("dataset_list")
    return render(request, "explorer/register.html", {"form": form})


# ---------------------------------------------------------------- datasets --
@login_required
def dataset_list(request):
    qs = Dataset.objects.select_related("organism", "platform").annotate(
        n_conditions=Count("conditions", distinct=True),
        n_specimens=Count("biospecimens", distinct=True),
    )
    if not is_curator(request.user):
        qs = qs.filter(status="published")
    organism = request.GET.get("organism", "")
    platform = request.GET.get("platform", "")
    condition = request.GET.get("condition", "").strip()
    q = request.GET.get("q", "").strip()
    if organism.isdigit():
        qs = qs.filter(organism_id=organism)
    if platform.isdigit():
        qs = qs.filter(platform_id=platform)
    if condition:
        qs = qs.filter(conditions__name__icontains=condition).distinct()
    if q:
        qs = qs.filter(Q(title__icontains=q) | Q(accession__icontains=q))
    page = Paginator(qs.order_by("-created_at", "accession"), 9).get_page(request.GET.get("page"))
    return render(request, "explorer/dataset_list.html", {
        "page": page, "organisms": Organism.objects.all(), "platforms": Platform.objects.all(),
        "sel": {"organism": organism, "platform": platform, "condition": condition, "q": q},
    })


@login_required
def dataset_detail(request, pk):
    ds = get_object_or_404(Dataset.objects.select_related("organism", "platform"), pk=pk)
    if ds.status != "published" and not is_curator(request.user):
        raise PermissionDenied
    conditions = ds.conditions.annotate(n_results=Count("results")).prefetch_related("biospecimens")
    specimens = ds.biospecimens.all()
    span = specimens.aggregate(first=Min("collection_date"), last=Max("collection_date"))
    tissues = sorted({s_.get_tissue_display() for s_ in specimens})
    results = ExpressionResult.objects.filter(condition__dataset=ds)
    cond_id = request.GET.get("condition", "")
    top_qs = results.select_related("gene", "condition")
    if cond_id.isdigit():
        top_qs = top_qs.filter(condition_id=cond_id)
    top = list(top_qs.order_by("-expression_value")[:10])
    biggest = float(top[0].expression_value) if top else 1.0
    for r in top:                                      # values used by the template
        fc = float(r.log2_fold_change)
        r.pct = max(4, round(float(r.expression_value) / biggest * 100)) if biggest else 4
        r.fold = round(2 ** abs(fc), 2)
        r.direction = "up" if fc >= 0.5 else "down" if fc <= -0.5 else "flat"
        r.significant = float(r.p_value) < 0.05
    summary = {
        "n_conditions": conditions.count(), "n_specimens": specimens.count(),
        "n_results": results.count(), "n_genes": results.values("gene").distinct().count(),
        "first": span["first"], "last": span["last"], "tissues": tissues,
        "control": next((c for c in conditions if c.is_control), None),
    }
    return render(request, "explorer/dataset_detail.html", {
        "ds": ds, "conditions": conditions, "top": top, "cond_id": cond_id, "summary": summary,
    })


@curator_required
def dataset_create(request):
    """New dataset page: the dataset AND its conditions, biospecimens and expression rows
    are entered together and saved in one database transaction (all or nothing)."""
    dform = f.DatasetForm(request.POST or None)
    cond_fs = f.build_formset(f.ConditionFormSet, request, "cond", initial=f.DEFAULT_CONDITION_ROWS)
    spec_fs = f.build_formset(f.SpecimenFormSet, request, "spec")
    res_fs = f.build_formset(f.ResultFormSet, request, "expr")
    if request.method == "POST":
        valid = [dform.is_valid(), cond_fs.is_valid(), spec_fs.is_valid(), res_fs.is_valid()]
        genes = f.validate_dataset_bundle(dform, cond_fs, spec_fs, res_fs)
        # add_error() in the cross-row checks marks a row invalid, so look at the rows again
        if all(valid) and not any(fm.errors for fs in (cond_fs, spec_fs, res_fs) for fm in fs.forms):
            try:
                with transaction.atomic():
                    ds = dform.save(commit=False)
                    ds.submitted_by = request.user
                    ds.save()
                    conds = {}
                    for _, cd in f.filled_rows(cond_fs):
                        c = Condition.objects.create(
                            dataset=ds, name=cd["name"].strip(),
                            description=cd["description"].strip(), is_control=cd["is_control"])
                        conds[c.name.lower()] = c
                    specimens = [
                        Biospecimen(dataset=ds, condition=conds[cd["condition"].strip().lower()],
                                    sample_code=cd["sample_code"].strip(), tissue=cd["tissue"] or "other",
                                    replicate_no=cd["replicate_no"], collection_date=cd["collection_date"])
                        for _, cd in f.filled_rows(spec_fs)]
                    Biospecimen.objects.bulk_create(specimens)
                    results = [
                        ExpressionResult(condition=conds[cd["condition"].strip().lower()],
                                         gene=genes[cd["gene"].strip().upper()],
                                         expression_value=cd["expression_value"],
                                         log2_fold_change=cd["log2_fold_change"],
                                         p_value=cd["p_value"], adj_p_value=cd["adj_p_value"])
                        for _, cd in f.filled_rows(res_fs)]
                    ExpressionResult.objects.bulk_create(results)
            except IntegrityError:
                dform.add_error(None, "The database rejected this data (a duplicate or out-of-range value). Nothing was saved.")
            else:
                messages.success(
                    request,
                    f"Dataset {ds.accession} saved with {len(conds)} condition(s), {len(specimens)} biospecimen(s) "
                    f"and {len(results)} expression row(s).")
                return redirect("dataset_detail", pk=ds.pk)
    return render(request, "explorer/dataset_new.html", {
        "dform": dform, "cond_fs": cond_fs, "spec_fs": spec_fs, "res_fs": res_fs})


@curator_required
def dataset_edit(request, pk):
    """Edit the dataset's own fields. Its conditions, biospecimens and measurements are
    edited from the dataset page (or added from the Upload page)."""
    ds = get_object_or_404(Dataset, pk=pk)
    form = f.DatasetForm(request.POST or None, instance=ds)
    if request.method == "POST" and form.is_valid():
        obj = form.save()
        messages.success(request, f"Dataset {obj.accession} saved.")
        return redirect("dataset_detail", pk=obj.pk)
    return render(request, "explorer/form.html", {
        "form": form, "title": "Edit dataset", "back": "dataset_list",
    })


@curator_required
def dataset_delete(request, pk):
    ds = get_object_or_404(Dataset, pk=pk)
    if request.method == "POST":
        if _delete_or_warn(request, ds, f"Dataset {ds.accession}"):
            return redirect("dataset_list")
        return redirect("dataset_detail", pk=pk)
    return render(request, "explorer/confirm_delete.html", {
        "obj": ds, "label": f"dataset {ds.accession}",
        "warning": "All its conditions, biospecimens and expression results will be deleted too.",
        "cancel": "dataset_detail", "cancel_arg": pk,
    })


# ------------------------------------------------------------- gene search --
@login_required
def gene_search(request):
    q = request.GET.get("q", "").strip()
    organism = request.GET.get("organism", "")
    min_fc = _dec(request.GET.get("min_fc"))
    max_p = _dec(request.GET.get("max_p"))
    direction = request.GET.get("direction", "")
    genes_qs = Gene.objects.select_related("organism")
    gene, results, matches = None, [], []
    errors = []
    if max_p is not None and not (0 <= max_p <= 1):
        errors.append("p-value cut-off must be between 0 and 1.")
        max_p = None
    if q:
        genes_qs = genes_qs.filter(Q(symbol__icontains=q) | Q(ensembl_id__icontains=q) | Q(full_name__icontains=q))
        if organism.isdigit():
            genes_qs = genes_qs.filter(organism_id=organism)
        matches = list(genes_qs[:20])
        exact = [g for g in matches if g.symbol.upper() == q.upper() or g.ensembl_id.upper() == q.upper()]
        sel = request.GET.get("gene")
        if sel and sel.isdigit():
            gene = next((g for g in matches if g.id == int(sel)), None) or Gene.objects.filter(pk=sel).first()
        elif exact:
            gene = exact[0]
        elif len(matches) == 1:
            gene = matches[0]
    if gene:
        res = ExpressionResult.objects.filter(gene=gene).select_related("condition__dataset")
        if not is_curator(request.user):
            res = res.filter(condition__dataset__status="published")
        if min_fc is not None:
            res = res.filter(log2_fold_change__gte=min_fc) if direction == "up" else \
                  res.filter(log2_fold_change__lte=-abs(min_fc)) if direction == "down" else \
                  res.filter(Q(log2_fold_change__gte=abs(min_fc)) | Q(log2_fold_change__lte=-abs(min_fc)))
        if max_p is not None:
            res = res.filter(p_value__lte=max_p)
        results = res.order_by("-log2_fold_change")
    my_lists = request.user.gene_lists.all() if request.user.is_authenticated else []
    return render(request, "explorer/gene_search.html", {
        "q": q, "gene": gene, "matches": matches, "results": results, "errors": errors,
        "organisms": Organism.objects.all(), "my_lists": my_lists,
        "pathways": gene.gene_pathways.select_related("pathway") if gene else [],
        "sel": {"organism": organism, "min_fc": request.GET.get("min_fc", ""),
                "max_p": request.GET.get("max_p", ""), "direction": direction},
    })


@login_required
@require_GET
def gene_autocomplete(request):
    """AJAX: suggest genes as the user types."""
    q = request.GET.get("q", "").strip()
    if len(q) < 2:
        return JsonResponse({"results": []})
    genes = Gene.objects.filter(Q(symbol__istartswith=q) | Q(ensembl_id__istartswith=q)
                                | Q(full_name__icontains=q)).select_related("organism")[:8]
    return JsonResponse({"results": [
        {"id": g.id, "symbol": g.symbol, "name": g.full_name, "organism": g.organism.name} for g in genes
    ]})


# ----------------------------------------------------------------- pathways --
@login_required
def pathway_list(request):
    q = request.GET.get("q", "").strip()
    qs = Pathway.objects.annotate(n_genes=Count("gene_pathways"))
    if q:
        qs = qs.filter(Q(name__icontains=q) | Q(code__icontains=q))
    return render(request, "explorer/pathway_list.html", {"pathways": qs, "q": q})


@login_required
def pathway_detail(request, pk):
    pw = get_object_or_404(Pathway, pk=pk)
    members = pw.gene_pathways.select_related("gene__organism").order_by("gene__symbol")
    my_lists = request.user.gene_lists.all()
    return render(request, "explorer/pathway_detail.html", {"pw": pw, "members": members, "my_lists": my_lists})


@curator_required
def pathway_edit(request, pk=None):
    pw = get_object_or_404(Pathway, pk=pk) if pk else None
    form = f.PathwayForm(request.POST or None, instance=pw)
    if request.method == "POST" and form.is_valid():
        obj = form.save()
        messages.success(request, f"Pathway {obj.name} saved.")
        return redirect("pathway_detail", pk=obj.pk)
    return render(request, "explorer/form.html", {
        "form": form, "title": "Edit pathway" if pw else "New pathway", "back": "pathway_list",
    })


@curator_required
def pathway_delete(request, pk):
    pw = get_object_or_404(Pathway, pk=pk)
    if request.method == "POST":
        if _delete_or_warn(request, pw, f"Pathway {pw.name}"):
            return redirect("pathway_list")
        return redirect("pathway_detail", pk=pk)
    return render(request, "explorer/confirm_delete.html", {
        "obj": pw, "label": f"pathway {pw.name}", "warning": "Its gene mappings will be removed too.",
        "cancel": "pathway_detail", "cancel_arg": pk,
    })


@curator_required
@require_POST
def pathway_add_gene(request, pk):
    pw = get_object_or_404(Pathway, pk=pk)
    form = f.GenePathwayForm({"gene": request.POST.get("gene"), "pathway": pw.pk,
                              "role": request.POST.get("role", "member") or "member"})
    if form.is_valid():
        if GenePathway.objects.filter(gene=form.cleaned_data["gene"], pathway=pw).exists():
            messages.warning(request, "That gene is already mapped to this pathway.")
        else:
            form.save()
            messages.success(request, "Gene mapped to pathway.")
    else:
        messages.error(request, "Choose a valid gene.")
    return redirect("pathway_detail", pk=pk)


@curator_required
@require_POST
def pathway_remove_gene(request, pk, mapping_id):
    get_object_or_404(GenePathway, pk=mapping_id, pathway_id=pk).delete()
    messages.success(request, "Gene mapping removed.")
    return redirect("pathway_detail", pk=pk)


# ---------------------------------------------------------------- gene lists --
@login_required
def gene_lists(request):
    """List page + create. ?list=<id> opens a list; ?q= filters lists by name."""
    form = f.SavedGeneListForm(request.POST or None, owner=request.user)
    if request.method == "POST" and form.is_valid():
        obj = form.save(commit=False)
        obj.owner = request.user
        obj.save()
        messages.success(request, f"List '{obj.name}' created.")
        return redirect(f"{request.path}?list={obj.pk}")
    lists = request.user.gene_lists.annotate(n_genes=Count("items"))
    q = request.GET.get("q", "").strip()
    if q:
        lists = lists.filter(name__icontains=q)
    current = None
    sel = request.GET.get("list")
    if sel and sel.isdigit():
        current = get_object_or_404(request.user.gene_lists, pk=sel)   # owner-only
    return render(request, "explorer/gene_lists.html", {
        "form": form, "lists": lists, "current": current, "q": q,
        "items": current.items.select_related("gene__organism") if current else [],
    })


@login_required
def gene_list_edit(request, pk):
    obj = get_object_or_404(request.user.gene_lists, pk=pk)
    form = f.SavedGeneListForm(request.POST or None, instance=obj, owner=request.user)
    if request.method == "POST" and form.is_valid():
        form.save()
        messages.success(request, "List updated.")
        return redirect(f"/lists/?list={obj.pk}")
    return render(request, "explorer/form.html", {"form": form, "title": "Edit gene list", "back": "gene_lists"})


@login_required
def gene_list_delete(request, pk):
    obj = get_object_or_404(request.user.gene_lists, pk=pk)
    if request.method == "POST":
        obj.delete()
        messages.success(request, "Gene list deleted.")
        return redirect("gene_lists")
    return render(request, "explorer/confirm_delete.html", {
        "obj": obj, "label": f"gene list '{obj.name}'", "warning": "The genes themselves are not deleted.",
        "cancel": "gene_lists", "cancel_arg": None,
    })


@login_required
@require_POST
def list_add_gene(request):
    """AJAX: add a gene to one of the user's lists without reloading."""
    gl = get_object_or_404(request.user.gene_lists, pk=request.POST.get("list_id") or 0)
    gene = get_object_or_404(Gene, pk=request.POST.get("gene_id") or 0)
    item, created = SavedGeneListItem.objects.get_or_create(gene_list=gl, gene=gene)
    from django.urls import reverse
    return JsonResponse({
        "ok": True, "created": created, "count": gl.items.count(),
        "message": f"{gene.symbol} added to '{gl.name}'." if created else f"{gene.symbol} is already in '{gl.name}'.",
        "item": {
            "symbol": gene.symbol, "name": gene.full_name, "organism": gene.organism.name,
            "chromosome": gene.chromosome,
            "remove_url": reverse("list_remove_gene", args=[item.pk]),
            "gene_url": f"{reverse('gene_search')}?q={gene.symbol}&organism={gene.organism_id}",
        },
    }, status=201 if created else 200)


@login_required
@require_POST
def list_remove_gene(request, item_id):
    """AJAX: remove a gene from a list."""
    item = get_object_or_404(SavedGeneListItem, pk=item_id, gene_list__owner=request.user)
    gl, symbol = item.gene_list, item.gene.symbol
    item.delete()
    return JsonResponse({"ok": True, "count": gl.items.count(), "message": f"{symbol} removed from '{gl.name}'."})


@login_required
def gene_list_export(request, pk):
    gl = get_object_or_404(request.user.gene_lists, pk=pk)
    resp = HttpResponse(content_type="text/csv")
    resp["Content-Disposition"] = f'attachment; filename="gene_list_{gl.pk}.csv"'
    w = csv.writer(resp)
    w.writerow(["symbol", "ensembl_id", "organism", "full_name", "chromosome", "pathways", "note"])
    for it in gl.items.select_related("gene__organism"):
        g = it.gene
        w.writerow([g.symbol, g.ensembl_id, g.organism.name, g.full_name, g.chromosome,
                    "; ".join(g.pathways.values_list("name", flat=True)), it.note])
    return resp


# ------------------------------------------------------------ curator upload --
@curator_required
def upload_expression(request):
    """One page, four forms + CSV: dataset / condition / biospecimen / expression row / bulk CSV."""
    forms_map = {
        "dataset": f.DatasetForm, "condition": f.ConditionForm, "specimen": f.BiospecimenForm,
        "result": f.ExpressionResultForm, "csv": f.ExpressionCSVForm,
    }
    bound = {}
    active = request.POST.get("form_type") if request.method == "POST" else request.GET.get("tab", "dataset")
    if request.method == "POST" and active in forms_map:
        form = forms_map[active](request.POST, request.FILES) if active == "csv" else forms_map[active](request.POST)
        if form.is_valid():
            if active == "csv":
                with transaction.atomic():
                    ExpressionResult.objects.bulk_create(form.cleaned_data["parsed_rows"])
                n = len(form.cleaned_data["parsed_rows"])
                messages.success(request, f"Imported {n} expression rows.")
            else:
                obj = form.save(commit=False)
                if active == "dataset":
                    obj.submitted_by = request.user
                obj.save()
                messages.success(request, f"{active.title()} saved: {obj}.")
            return redirect(f"{request.path}?tab={active}")
        bound[active] = form
    ctx = {"active": active if active in forms_map else "dataset"}
    # ?dataset=<id> (links from the dataset page) pre-selects the dataset in the forms
    ds_id = request.GET.get("dataset", "")
    preset = Dataset.objects.filter(pk=ds_id).first() if ds_id.isdigit() else None
    for key, cls in forms_map.items():
        if key in bound:
            ctx[f"form_{key}"] = bound[key]
            continue
        form = cls(initial={"dataset": preset.pk}) if preset and key in ("condition", "specimen", "csv") else cls()
        if preset and key == "result":
            form.fields["condition"].queryset = Condition.objects.filter(dataset=preset)
            form.fields["gene"].queryset = Gene.objects.filter(organism=preset.organism)
        ctx[f"form_{key}"] = form
    ctx["preset"] = preset
    ctx["recent"] = ExpressionResult.objects.select_related("gene", "condition__dataset").order_by("-id")[:8]
    ctx["conditions_json"] = list(Condition.objects.values("id", "name", "dataset_id"))
    return render(request, "explorer/upload_expression.html", ctx)


@curator_required
def result_edit(request, pk):
    obj = get_object_or_404(ExpressionResult, pk=pk)
    form = f.ExpressionResultForm(request.POST or None, instance=obj)
    if request.method == "POST" and form.is_valid():
        form.save()
        messages.success(request, "Expression result updated.")
        return redirect("dataset_detail", pk=obj.condition.dataset_id)
    return render(request, "explorer/form.html", {
        "form": form, "title": f"Edit {obj.gene.symbol} / {obj.condition.name}", "back": "upload_expression"})


@curator_required
def result_delete(request, pk):
    obj = get_object_or_404(ExpressionResult, pk=pk)
    ds_id = obj.condition.dataset_id
    if request.method == "POST":
        obj.delete()
        messages.success(request, "Expression result deleted.")
        return redirect("dataset_detail", pk=ds_id)
    return render(request, "explorer/confirm_delete.html", {
        "obj": obj, "label": f"result {obj}", "warning": "", "cancel": "dataset_detail", "cancel_arg": ds_id})


@curator_required
def condition_edit(request, pk):
    obj = get_object_or_404(Condition, pk=pk)
    form = f.ConditionForm(request.POST or None, instance=obj)
    if request.method == "POST" and form.is_valid():
        form.save()
        messages.success(request, "Condition updated.")
        return redirect("dataset_detail", pk=obj.dataset_id)
    return render(request, "explorer/form.html", {"form": form, "title": "Edit condition", "back": "dataset_list"})


@curator_required
def condition_delete(request, pk):
    obj = get_object_or_404(Condition, pk=pk)
    ds_id = obj.dataset_id
    if request.method == "POST":
        obj.delete()
        messages.success(request, "Condition deleted.")
        return redirect("dataset_detail", pk=ds_id)
    return render(request, "explorer/confirm_delete.html", {
        "obj": obj, "label": f"condition {obj.name}",
        "warning": "Its biospecimens and expression results will be deleted too.",
        "cancel": "dataset_detail", "cancel_arg": ds_id})


@curator_required
def specimen_edit(request, pk):
    obj = get_object_or_404(Biospecimen, pk=pk)
    form = f.BiospecimenForm(request.POST or None, instance=obj)
    if request.method == "POST" and form.is_valid():
        form.save()
        messages.success(request, "Biospecimen updated.")
        return redirect("dataset_detail", pk=obj.dataset_id)
    return render(request, "explorer/form.html", {"form": form, "title": "Edit biospecimen", "back": "dataset_list"})


@curator_required
def specimen_delete(request, pk):
    obj = get_object_or_404(Biospecimen, pk=pk)
    ds_id = obj.dataset_id
    if request.method == "POST":
        obj.delete()
        messages.success(request, "Biospecimen deleted.")
        return redirect("dataset_detail", pk=ds_id)
    return render(request, "explorer/confirm_delete.html", {
        "obj": obj, "label": f"biospecimen {obj.sample_code}", "warning": "",
        "cancel": "dataset_detail", "cancel_arg": ds_id})


# --------------------------------------------------------------- reference data --
@curator_required
def reference_data(request):
    """Curator page to manage organisms, platforms and genes (full CRUD via forms)."""
    tab = request.GET.get("tab", "organism")
    cfg = {"organism": (Organism, f.OrganismForm), "platform": (Platform, f.PlatformForm), "gene": (Gene, f.GeneForm)}
    if tab not in cfg:
        tab = "organism"
    model, form_cls = cfg[tab]
    edit_id = request.GET.get("edit")
    instance = get_object_or_404(model, pk=edit_id) if edit_id and edit_id.isdigit() else None
    form = form_cls(request.POST or None, instance=instance)
    if request.method == "POST" and form.is_valid():
        form.save()
        messages.success(request, f"{tab.title()} saved.")
        return redirect(f"{request.path}?tab={tab}")
    rows = model.objects.all()
    if tab == "gene":
        q = request.GET.get("q", "").strip()
        if q:
            rows = rows.filter(Q(symbol__icontains=q) | Q(ensembl_id__icontains=q))
        rows = rows.select_related("organism")[:100]
    return render(request, "explorer/reference_data.html", {
        "tab": tab, "form": form, "rows": rows, "editing": instance, "q": request.GET.get("q", "")})


@curator_required
@require_POST
def reference_delete(request, tab, pk):
    """Reference rows (organism, platform, gene) are parents of foreign keys: they are never deleted from the UI."""
    messages.error(request, "Reference data cannot be deleted because other tables reference it (foreign key).")
    return redirect(f"/reference/?tab={tab}")
