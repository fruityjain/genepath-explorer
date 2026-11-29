import csv
import io
from decimal import Decimal, InvalidOperation

from django import forms
from django.contrib.auth.forms import UserCreationForm
from django.forms import formset_factory
from django.contrib.auth.models import User

from .models import (
    Biospecimen, Condition, Dataset, ExpressionResult, Gene, Organism,
    Pathway, GenePathway, Platform, SavedGeneList, UserProfile,
)


class RegisterForm(UserCreationForm):
    email = forms.EmailField(required=True)
    institution = forms.CharField(max_length=150, required=False)

    class Meta:
        model = User
        fields = ("username", "email", "password1", "password2")

    def clean_email(self):
        email = self.cleaned_data["email"].lower()
        if User.objects.filter(email__iexact=email).exists():
            raise forms.ValidationError("An account with this email already exists.")
        return email

    def save(self, commit=True):
        user = super().save(commit=commit)
        if commit:
            UserProfile.objects.create(
                user=user, role="researcher", institution=self.cleaned_data.get("institution", ""),
            )
        return user


class DatasetForm(forms.ModelForm):
    class Meta:
        model = Dataset
        fields = ["accession", "title", "description", "organism", "platform", "status"]
        widgets = {"description": forms.Textarea(attrs={"rows": 3})}

    def clean_accession(self):
        return self.cleaned_data["accession"].strip().upper()


class ConditionForm(forms.ModelForm):
    class Meta:
        model = Condition
        fields = ["dataset", "name", "description", "is_control"]


class BiospecimenForm(forms.ModelForm):
    class Meta:
        model = Biospecimen
        fields = ["dataset", "condition", "sample_code", "tissue", "replicate_no", "collection_date"]
        widgets = {"collection_date": forms.DateInput(attrs={"type": "date"})}

    def clean(self):
        data = super().clean()
        ds, cond = data.get("dataset"), data.get("condition")
        if ds and cond and cond.dataset_id != ds.id:
            self.add_error("condition", "This condition does not belong to the selected dataset.")
        return data


class ExpressionResultForm(forms.ModelForm):
    class Meta:
        model = ExpressionResult
        fields = ["condition", "gene", "expression_value", "log2_fold_change", "p_value", "adj_p_value"]

    def clean(self):
        data = super().clean()
        cond, gene = data.get("condition"), data.get("gene")
        # cross-table rule (a SQL CHECK cannot look at other tables)
        if cond and gene and gene.organism_id != cond.dataset.organism_id:
            self.add_error("gene", "Gene organism must match the dataset's organism.")
        for f in ("p_value", "adj_p_value"):
            v = data.get(f)
            if v is not None and not (Decimal(0) <= v <= Decimal(1)):
                self.add_error(f, "Must be between 0 and 1.")
        v = data.get("expression_value")
        if v is not None and v < 0:
            self.add_error("expression_value", "Expression value cannot be negative.")
        return data


class GeneForm(forms.ModelForm):
    class Meta:
        model = Gene
        fields = ["organism", "symbol", "ensembl_id", "full_name", "chromosome", "gene_type"]

    def clean_symbol(self):
        return self.cleaned_data["symbol"].strip()


class OrganismForm(forms.ModelForm):
    class Meta:
        model = Organism
        fields = ["name", "common_name", "taxonomy_id"]


class PlatformForm(forms.ModelForm):
    class Meta:
        model = Platform
        fields = ["name", "technology", "vendor"]


class PathwayForm(forms.ModelForm):
    class Meta:
        model = Pathway
        fields = ["code", "name", "description", "source"]
        widgets = {"description": forms.Textarea(attrs={"rows": 3})}


class GenePathwayForm(forms.ModelForm):
    class Meta:
        model = GenePathway
        fields = ["gene", "pathway", "role"]


class SavedGeneListForm(forms.ModelForm):
    class Meta:
        model = SavedGeneList
        fields = ["name", "notes"]

    def __init__(self, *args, owner=None, **kwargs):
        super().__init__(*args, **kwargs)
        self.owner = owner

    def clean_name(self):
        name = self.cleaned_data["name"].strip()
        qs = SavedGeneList.objects.filter(owner=self.owner, name__iexact=name)
        if self.instance.pk:
            qs = qs.exclude(pk=self.instance.pk)
        if qs.exists():
            raise forms.ValidationError("You already have a list with this name.")
        return name


class ExpressionCSVForm(forms.Form):
    """Bulk upload: columns condition, gene_symbol, expression_value,
    log2_fold_change, p_value, adj_p_value. Whole file rejected if any row is bad."""
    dataset = forms.ModelChoiceField(queryset=Dataset.objects.all())
    csv_file = forms.FileField(label="CSV file")

    REQUIRED = ["condition", "gene_symbol", "expression_value", "log2_fold_change", "p_value", "adj_p_value"]

    def clean_csv_file(self):
        f = self.cleaned_data["csv_file"]
        if not f.name.lower().endswith(".csv"):
            raise forms.ValidationError("Please upload a .csv file.")
        if f.size > 2 * 1024 * 1024:
            raise forms.ValidationError("File too large (max 2 MB).")
        return f

    def clean(self):
        data = super().clean()
        ds, f = data.get("dataset"), data.get("csv_file")
        if not ds or not f:
            return data
        try:
            text = f.read().decode("utf-8-sig")
        except UnicodeDecodeError:
            raise forms.ValidationError("File must be UTF-8 text.")
        reader = csv.DictReader(io.StringIO(text))
        missing = [c for c in self.REQUIRED if c not in (reader.fieldnames or [])]
        if missing:
            raise forms.ValidationError(f"Missing column(s): {', '.join(missing)}")

        conds = {c.name.lower(): c for c in ds.conditions.all()}
        genes = {g.symbol.upper(): g for g in Gene.objects.filter(organism=ds.organism)}
        rows, errors, seen = [], [], set()
        for n, row in enumerate(reader, start=2):
            try:
                cond = conds[row["condition"].strip().lower()]
            except KeyError:
                errors.append(f"Row {n}: unknown condition '{row['condition']}'.")
                continue
            gene = genes.get(row["gene_symbol"].strip().upper())
            if gene is None:
                errors.append(f"Row {n}: gene '{row['gene_symbol']}' not found for {ds.organism}.")
                continue
            try:
                ev, fc = Decimal(row["expression_value"]), Decimal(row["log2_fold_change"])
                p, adj = Decimal(row["p_value"]), Decimal(row["adj_p_value"])
            except (InvalidOperation, TypeError):
                errors.append(f"Row {n}: numeric value expected.")
                continue
            if ev < 0 or not (0 <= p <= 1) or not (0 <= adj <= 1):
                errors.append(f"Row {n}: expression must be >= 0 and p-values within 0-1.")
                continue
            key = (cond.id, gene.id)
            if key in seen or ExpressionResult.objects.filter(condition=cond, gene=gene).exists():
                errors.append(f"Row {n}: duplicate entry for {gene.symbol} / {cond.name}.")
                continue
            seen.add(key)
            rows.append(ExpressionResult(condition=cond, gene=gene, expression_value=ev,
                                         log2_fold_change=fc, p_value=p, adj_p_value=adj))
            if len(errors) >= 25:
                errors.append("... more errors omitted.")
                break
        if not rows and not errors:
            raise forms.ValidationError("The CSV has no data rows.")
        if errors:
            raise forms.ValidationError(errors)
        data["parsed_rows"] = rows
        return data


# ---------------------------------------------------------------------------
# "New dataset" page: dataset + conditions + biospecimens + expression rows in ONE
# submit. The three row groups are Django formsets. Biospecimen and expression rows
# point at a condition by its NAME (the condition does not exist in the database
# yet), so the cross-row checks live in validate_dataset_bundle() below.
# ---------------------------------------------------------------------------
class _RowForm(forms.Form):
    """Base for the repeating rows: every input gets an aria-label (the column header
    is hidden on phones)."""
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        for name, field in self.fields.items():
            field.widget.attrs.setdefault("aria-label", field.label or name.replace("_", " ").capitalize())


class ConditionRowForm(_RowForm):
    name = forms.CharField(max_length=120, label="Condition name",
                           widget=forms.TextInput(attrs={"placeholder": "e.g. Control"}))
    description = forms.CharField(max_length=255, required=False,
                                  widget=forms.TextInput(attrs={"placeholder": "Short description (optional)"}))
    is_control = forms.BooleanField(required=False, label="Control group")


class SpecimenRowForm(_RowForm):
    condition = forms.CharField(max_length=120, label="Condition", widget=forms.TextInput(
        attrs={"list": "cond-names", "placeholder": "Pick a condition", "autocomplete": "off"}))
    sample_code = forms.CharField(max_length=60, label="Sample code",
                                  widget=forms.TextInput(attrs={"placeholder": "e.g. S1-C1"}))
    tissue = forms.ChoiceField(choices=[("", "Tissue")] + Biospecimen.TISSUE, required=False)
    replicate_no = forms.IntegerField(min_value=1, initial=1, label="Replicate")
    collection_date = forms.DateField(required=False, label="Collected",
                                      widget=forms.DateInput(attrs={"type": "date"}))


class ResultRowForm(_RowForm):
    condition = forms.CharField(max_length=120, label="Condition", widget=forms.TextInput(
        attrs={"list": "cond-names", "placeholder": "Pick a condition", "autocomplete": "off"}))
    gene = forms.CharField(max_length=30, label="Gene symbol", widget=forms.TextInput(
        attrs={"list": "gene-options", "placeholder": "e.g. TP53", "autocomplete": "off"}))
    expression_value = forms.DecimalField(max_digits=10, decimal_places=3, min_value=0, label="Expression",
                                          widget=forms.NumberInput(attrs={"step": "any"}))
    log2_fold_change = forms.DecimalField(max_digits=8, decimal_places=3, initial=Decimal("0"), label="log2 FC",
                                          widget=forms.NumberInput(attrs={"step": "any"}))
    p_value = forms.DecimalField(max_digits=10, decimal_places=9, min_value=0, max_value=1,
                                 initial=Decimal("1"), label="p-value", widget=forms.NumberInput(attrs={"step": "any"}))
    adj_p_value = forms.DecimalField(max_digits=10, decimal_places=9, min_value=0, max_value=1,
                                     initial=Decimal("1"), label="Adj. p", widget=forms.NumberInput(attrs={"step": "any"}))


ConditionFormSet = formset_factory(ConditionRowForm, extra=0)    # starts from DEFAULT_CONDITION_ROWS
SpecimenFormSet = formset_factory(SpecimenRowForm, extra=3)      # 3 blank rows to start with
ResultFormSet = formset_factory(ResultRowForm, extra=2)

# Rows suggested on the empty page. Blank/untouched rows are ignored on save.
DEFAULT_CONDITION_ROWS = [
    {"name": "Control", "description": "Untreated / vehicle group", "is_control": True},
    {"name": "Treated", "description": "", "is_control": False},
]


def build_formset(cls, request, prefix, initial=None):
    """Bound formset on POST, otherwise an unbound one. If the posted data has no
    management form (a plain dataset-only POST), that row group is simply empty."""
    if request.method == "POST":
        data = request.POST
        if f"{prefix}-TOTAL_FORMS" not in data:
            data = {f"{prefix}-TOTAL_FORMS": "0", f"{prefix}-INITIAL_FORMS": "0"}
        return cls(data, prefix=prefix)
    return cls(prefix=prefix, initial=initial)


def filled_rows(formset):
    """(form, cleaned_data) for rows the user filled in; untouched blank rows are skipped."""
    return [(fm, fm.cleaned_data) for fm in formset.forms
            if getattr(fm, "cleaned_data", None) and not fm.errors]


def validate_dataset_bundle(dform, cond_fs, spec_fs, res_fs):
    """Cross-row rules that one form cannot check on its own. Errors are attached to the
    offending row. Returns {gene symbol (upper-case): Gene} for the expression rows."""
    names = {}
    for fm, cd in filled_rows(cond_fs):
        key = cd["name"].strip().lower()
        if key in names:
            fm.add_error("name", "Duplicate condition name in this dataset.")
        else:
            names[key] = cd["name"].strip()

    codes = set()
    for fm, cd in filled_rows(spec_fs):
        if cd["condition"].strip().lower() not in names:
            fm.add_error("condition", "Not one of the conditions above.")
        code = cd["sample_code"].strip().lower()
        if code in codes:
            fm.add_error("sample_code", "Duplicate sample code in this dataset.")
        codes.add(code)

    organism = getattr(dform, "cleaned_data", {}).get("organism")
    result_rows = filled_rows(res_fs)
    genes = {}
    if organism and result_rows:
        genes = {g.symbol.upper(): g for g in Gene.objects.filter(organism=organism)}
    seen = set()
    for fm, cd in result_rows:
        cond_key = cd["condition"].strip().lower()
        if cond_key not in names:
            fm.add_error("condition", "Not one of the conditions above.")
        symbol = cd["gene"].strip().upper()
        if organism and symbol not in genes:
            fm.add_error("gene", f"'{cd['gene'].strip()}' is not a {organism.name} gene. Add it under Reference first.")
        elif (cond_key, symbol) in seen:
            fm.add_error("gene", "This gene is already listed for this condition.")
        seen.add((cond_key, symbol))
    return genes
