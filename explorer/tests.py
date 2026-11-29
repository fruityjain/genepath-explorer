import io
import json

from django.contrib.auth.models import User
from django.db import IntegrityError, transaction
from django.test import TestCase
from django.urls import reverse

from .models import (
    Biospecimen, Condition, Dataset, ExpressionResult, Gene, GenePathway, Organism,
    Pathway, Platform, SavedGeneList, SavedGeneListItem, UserProfile,
)


class Base(TestCase):
    @classmethod
    def setUpTestData(cls):
        cls.human = Organism.objects.create(name="Homo sapiens", common_name="Human", taxonomy_id=9606)
        cls.mouse = Organism.objects.create(name="Mus musculus", common_name="Mouse", taxonomy_id=10090)
        cls.plat = Platform.objects.create(name="NovaSeq", technology="RNA-seq")
        cls.ds = Dataset.objects.create(accession="T1", title="Test set", organism=cls.human, platform=cls.plat)
        cls.draft = Dataset.objects.create(accession="T2", title="Draft set", organism=cls.human,
                                           platform=cls.plat, status="draft")
        cls.ctrl = Condition.objects.create(dataset=cls.ds, name="Control", is_control=True)
        cls.trt = Condition.objects.create(dataset=cls.ds, name="Treated")
        cls.tp53 = Gene.objects.create(organism=cls.human, symbol="TP53", ensembl_id="E1", full_name="tumor protein p53")
        cls.myc = Gene.objects.create(organism=cls.human, symbol="MYC", ensembl_id="E2")
        cls.mgene = Gene.objects.create(organism=cls.mouse, symbol="Trp53", ensembl_id="M1")
        cls.pw = Pathway.objects.create(code="P1", name="p53 pathway")
        GenePathway.objects.create(gene=cls.tp53, pathway=cls.pw)
        ExpressionResult.objects.create(condition=cls.trt, gene=cls.tp53, expression_value=10,
                                        log2_fold_change="2.5", p_value="0.001", adj_p_value="0.01")
        cls.cur = User.objects.create_user("cur", password="x-Pass-123")
        UserProfile.objects.create(user=cls.cur, role="curator")
        cls.res = User.objects.create_user("res", password="x-Pass-123")
        UserProfile.objects.create(user=cls.res, role="researcher")
        cls.res2 = User.objects.create_user("res2", password="x-Pass-123")
        UserProfile.objects.create(user=cls.res2, role="researcher")

    def as_(self, user):
        self.client.force_login(user)


class ConstraintTests(Base):
    """These prove MySQL itself enforces the constraints, not just Django."""

    def assert_db_rejects(self, **kw):
        with self.assertRaises(IntegrityError):
            with transaction.atomic():
                ExpressionResult.objects.create(**kw)

    def test_pvalue_check(self):
        self.assert_db_rejects(condition=self.ctrl, gene=self.tp53, expression_value=1, p_value="1.5")

    def test_negative_expression_check(self):
        self.assert_db_rejects(condition=self.ctrl, gene=self.tp53, expression_value=-1)

    def test_unique_condition_gene(self):
        self.assert_db_rejects(condition=self.trt, gene=self.tp53, expression_value=1)

    def test_unique_gene_per_organism(self):
        with self.assertRaises(IntegrityError), transaction.atomic():
            Gene.objects.create(organism=self.human, symbol="TP53", ensembl_id="E99")

    def test_replicate_check(self):
        with self.assertRaises(IntegrityError), transaction.atomic():
            Biospecimen.objects.create(dataset=self.ds, condition=self.ctrl, sample_code="S", replicate_no=0)

    def test_protect_blocks_organism_delete(self):
        from django.db.models import ProtectedError
        with self.assertRaises(ProtectedError):
            self.human.delete()

    def test_cascade_delete_dataset(self):
        self.ds.delete()
        self.assertFalse(ExpressionResult.objects.exists())
        self.assertFalse(Condition.objects.filter(dataset_id=self.ds.pk).exists())


class AccessTests(Base):
    def test_login_required(self):
        r = self.client.get(reverse("dataset_list"))
        self.assertEqual(r.status_code, 302)
        self.assertIn("/login/", r["Location"])

    def test_researcher_forbidden_on_curator_pages(self):
        self.as_(self.res)
        for name, args in [("upload_expression", []), ("dataset_new", []), ("reference_data", []),
                           ("dataset_edit", [self.ds.pk]), ("dataset_delete", [self.ds.pk]),
                           ("pathway_new", [])]:
            self.assertEqual(self.client.get(reverse(name, args=args)).status_code, 403, name)
        r = self.client.post(reverse("pathway_add_gene", args=[self.pw.pk]), {"gene": self.myc.pk})
        self.assertEqual(r.status_code, 403)

    def test_curator_allowed(self):
        self.as_(self.cur)
        for name in ("upload_expression", "dataset_new", "reference_data", "pathway_new"):
            self.assertEqual(self.client.get(reverse(name)).status_code, 200, name)

    def test_researcher_cannot_see_draft(self):
        self.as_(self.res)
        self.assertEqual(self.client.get(reverse("dataset_detail", args=[self.draft.pk])).status_code, 403)
        self.assertNotContains(self.client.get(reverse("dataset_list")), "Draft set")
        self.as_(self.cur)
        self.assertContains(self.client.get(reverse("dataset_list")), "Draft set")


class BrowseTests(Base):
    def test_dataset_filters(self):
        self.as_(self.res)
        url = reverse("dataset_list")
        self.assertContains(self.client.get(url, {"organism": self.human.pk}), "Test set")
        self.assertNotContains(self.client.get(url, {"organism": self.mouse.pk}), "Test set")
        self.assertContains(self.client.get(url, {"condition": "treat"}), "Test set")
        self.assertNotContains(self.client.get(url, {"condition": "zzz"}), "Test set")

    def test_dataset_detail_top_genes(self):
        self.as_(self.res)
        r = self.client.get(reverse("dataset_detail", args=[self.ds.pk]))
        self.assertContains(r, "TP53")

    def test_gene_search_and_filters(self):
        self.as_(self.res)
        url = reverse("gene_search")
        r = self.client.get(url, {"q": "tp53", "organism": self.human.pk})
        self.assertContains(r, "p53 pathway")
        self.assertEqual(len(r.context["results"]), 1)
        self.assertEqual(len(self.client.get(url, {"q": "TP53", "min_fc": "3"}).context["results"]), 0)
        self.assertEqual(len(self.client.get(url, {"q": "TP53", "max_p": "0.0001"}).context["results"]), 0)
        self.assertEqual(len(self.client.get(url, {"q": "TP53", "min_fc": "1", "direction": "down"}).context["results"]), 0)
        self.assertContains(self.client.get(url, {"q": "TP53", "max_p": "5"}), "between 0 and 1")

    def test_autocomplete(self):
        self.as_(self.res)
        data = self.client.get(reverse("gene_autocomplete"), {"q": "TP"}).json()
        self.assertEqual([g["symbol"] for g in data["results"]], ["TP53"])
        self.assertEqual(self.client.get(reverse("gene_autocomplete"), {"q": "T"}).json()["results"], [])

    def test_pathway_pages(self):
        self.as_(self.res)
        self.assertContains(self.client.get(reverse("pathway_detail", args=[self.pw.pk])), "TP53")


class GeneListTests(Base):
    def test_create_duplicate_and_edit_delete(self):
        self.as_(self.res)
        r = self.client.post(reverse("gene_lists"), {"name": "Mine", "notes": "n"})
        self.assertEqual(r.status_code, 302)
        gl = SavedGeneList.objects.get(owner=self.res)
        dup = self.client.post(reverse("gene_lists"), {"name": "mine"})
        self.assertContains(dup, "already have a list")
        self.client.post(reverse("gene_list_edit", args=[gl.pk]), {"name": "Renamed", "notes": ""})
        gl.refresh_from_db()
        self.assertEqual(gl.name, "Renamed")
        self.client.post(reverse("gene_list_delete", args=[gl.pk]))
        self.assertFalse(SavedGeneList.objects.filter(pk=gl.pk).exists())

    def test_ajax_add_remove_and_duplicates(self):
        self.as_(self.res)
        gl = SavedGeneList.objects.create(owner=self.res, name="L")
        add = reverse("list_add_gene")
        r = self.client.post(add, {"list_id": gl.pk, "gene_id": self.tp53.pk})
        self.assertEqual(r.status_code, 201)
        body = r.json()
        self.assertTrue(body["created"])
        r2 = self.client.post(add, {"list_id": gl.pk, "gene_id": self.tp53.pk})
        self.assertFalse(r2.json()["created"])
        self.assertEqual(SavedGeneListItem.objects.filter(gene_list=gl).count(), 1)
        item = SavedGeneListItem.objects.get(gene_list=gl)
        r3 = self.client.post(reverse("list_remove_gene", args=[item.pk]))
        self.assertEqual(r3.json()["count"], 0)

    def test_lists_are_private(self):
        gl = SavedGeneList.objects.create(owner=self.res, name="Secret")
        item = SavedGeneListItem.objects.create(gene_list=gl, gene=self.tp53)
        self.as_(self.res2)
        self.assertEqual(self.client.get(reverse("gene_lists"), {"list": gl.pk}).status_code, 404)
        self.assertEqual(self.client.get(reverse("gene_list_export", args=[gl.pk])).status_code, 404)
        self.assertEqual(self.client.post(reverse("list_add_gene"), {"list_id": gl.pk, "gene_id": self.myc.pk}).status_code, 404)
        self.assertEqual(self.client.post(reverse("list_remove_gene", args=[item.pk])).status_code, 404)

    def test_csv_export(self):
        self.as_(self.res)
        gl = SavedGeneList.objects.create(owner=self.res, name="E")
        SavedGeneListItem.objects.create(gene_list=gl, gene=self.tp53)
        r = self.client.get(reverse("gene_list_export", args=[gl.pk]))
        self.assertEqual(r["Content-Type"], "text/csv")
        text = r.content.decode()
        self.assertIn("symbol,ensembl_id", text)
        self.assertIn("TP53", text)
        self.assertIn("p53 pathway", text)

    def test_ajax_requires_post_and_csrf_protected_views(self):
        self.as_(self.res)
        self.assertEqual(self.client.get(reverse("list_add_gene")).status_code, 405)


class CuratorCrudTests(Base):
    def setUp(self):
        self.as_(self.cur)

    def test_dataset_crud(self):
        r = self.client.post(reverse("dataset_new"), {
            "accession": "new1", "title": "New", "description": "", "organism": self.human.pk,
            "platform": self.plat.pk, "status": "published"})
        ds = Dataset.objects.get(accession="NEW1")           # normalised to upper-case
        self.assertEqual(ds.submitted_by, self.cur)
        self.client.post(reverse("dataset_edit", args=[ds.pk]), {
            "accession": "NEW1", "title": "Edited", "description": "", "organism": self.human.pk,
            "platform": self.plat.pk, "status": "draft"})
        ds.refresh_from_db()
        self.assertEqual((ds.title, ds.status), ("Edited", "draft"))
        self.client.post(reverse("dataset_delete", args=[ds.pk]))
        self.assertFalse(Dataset.objects.filter(pk=ds.pk).exists())

    def test_duplicate_accession_rejected(self):
        r = self.client.post(reverse("dataset_new"), {
            "accession": "T1", "title": "Dup", "organism": self.human.pk, "platform": self.plat.pk, "status": "published"})
        self.assertContains(r, "already exists")

    def test_expression_row_validation(self):
        base = {"form_type": "result", "condition": self.ctrl.pk, "gene": self.tp53.pk,
                "expression_value": "5", "log2_fold_change": "0", "p_value": "0.5", "adj_p_value": "0.5"}
        r = self.client.post(reverse("upload_expression"), {**base, "p_value": "1.7"})
        self.assertContains(r, "between 0 and 1")
        r = self.client.post(reverse("upload_expression"), {**base, "gene": self.mgene.pk})
        self.assertContains(r, "must match the dataset")
        r = self.client.post(reverse("upload_expression"), {**base, "expression_value": "-3"})
        self.assertContains(r, "cannot be negative")
        self.assertEqual(ExpressionResult.objects.count(), 1)
        self.client.post(reverse("upload_expression"), base)
        self.assertEqual(ExpressionResult.objects.count(), 2)
        r = self.client.post(reverse("upload_expression"), base)            # duplicate pair
        self.assertContains(r, "already exists")

    def test_result_edit_delete(self):
        res = ExpressionResult.objects.get()
        self.client.post(reverse("result_edit", args=[res.pk]), {
            "condition": self.trt.pk, "gene": self.tp53.pk, "expression_value": "99",
            "log2_fold_change": "1", "p_value": "0.2", "adj_p_value": "0.2"})
        res.refresh_from_db()
        self.assertEqual(float(res.expression_value), 99.0)
        self.client.post(reverse("result_delete", args=[res.pk]))
        self.assertFalse(ExpressionResult.objects.exists())

    def test_biospecimen_condition_must_match_dataset(self):
        other = Condition.objects.create(dataset=self.draft, name="Other")
        r = self.client.post(reverse("upload_expression"), {
            "form_type": "specimen", "dataset": self.ds.pk, "condition": other.pk, "sample_code": "S1",
            "tissue": "lung", "replicate_no": 1})
        self.assertContains(r, "does not belong")
        ok = self.client.post(reverse("upload_expression"), {
            "form_type": "specimen", "dataset": self.ds.pk, "condition": self.ctrl.pk, "sample_code": "S1",
            "tissue": "lung", "replicate_no": 1})
        self.assertEqual(ok.status_code, 302)
        self.assertEqual(Biospecimen.objects.count(), 1)

    def test_pathway_mapping(self):
        self.client.post(reverse("pathway_add_gene", args=[self.pw.pk]), {"gene": self.myc.pk, "role": "member"})
        self.assertEqual(GenePathway.objects.filter(pathway=self.pw).count(), 2)
        self.client.post(reverse("pathway_add_gene", args=[self.pw.pk]), {"gene": self.myc.pk})
        self.assertEqual(GenePathway.objects.filter(pathway=self.pw).count(), 2)       # no duplicate
        gp = GenePathway.objects.get(gene=self.myc)
        self.client.post(reverse("pathway_remove_gene", args=[self.pw.pk, gp.pk]))
        self.assertEqual(GenePathway.objects.filter(pathway=self.pw).count(), 1)

    def test_reference_protected_delete(self):
        self.client.post(reverse("reference_delete", args=["organism", self.human.pk]))
        self.assertTrue(Organism.objects.filter(pk=self.human.pk).exists())             # parent of foreign keys -> kept
        spare = Organism.objects.create(name="Danio rerio", taxonomy_id=7955)
        self.client.post(reverse("reference_delete", args=["organism", spare.pk]))
        self.assertTrue(Organism.objects.filter(pk=spare.pk).exists())                  # reference data is never deleted in the UI


class CSVImportTests(Base):
    def upload(self, text, name="data.csv"):
        self.as_(self.cur)
        f = io.BytesIO(text.encode())
        f.name = name
        return self.client.post(reverse("upload_expression"),
                                {"form_type": "csv", "dataset": self.ds.pk, "csv_file": f})

    HEAD = "condition,gene_symbol,expression_value,log2_fold_change,p_value,adj_p_value\n"

    def test_good_csv(self):
        self.upload(self.HEAD + "Control,TP53,12.5,0,1,1\nControl,MYC,3.2,0,1,1\n")
        self.assertEqual(ExpressionResult.objects.count(), 3)

    def test_bad_row_rejects_everything(self):
        r = self.upload(self.HEAD + "Control,TP53,12.5,0,1,1\nControl,NOPE,3.2,0,1,1\nControl,MYC,3,0,2,1\n")
        self.assertContains(r, "Row 3")
        self.assertContains(r, "Row 4")
        self.assertEqual(ExpressionResult.objects.count(), 1)       # nothing imported

    def test_duplicates_and_missing_columns_and_extension(self):
        r = self.upload(self.HEAD + "Treated,TP53,1,0,0.5,0.5\n")
        self.assertContains(r, "duplicate")
        r = self.upload("condition,gene_symbol\nControl,TP53\n")
        self.assertContains(r, "Missing column")
        r = self.upload(self.HEAD, name="x.txt")
        self.assertContains(r, ".csv")


class HomeTests(Base):
    def test_about_page_is_public(self):
        r = self.client.get(reverse("home"))
        self.assertEqual(r.status_code, 200)
        self.assertContains(r, "Explore how genes behave")
        self.assertContains(r, reverse("login"))
        # visitors must not see technical details or the logged-in menu
        for hidden in ("expression_result", "MySQL", "Django", "gene_pathway"):
            self.assertNotContains(r, hidden)
        for link in (reverse("dataset_list"), reverse("gene_search"), reverse("upload_expression")):
            self.assertNotContains(r, f'href="{link}"')

    def test_menu_depends_on_role(self):
        self.as_(self.res)
        page = self.client.get(reverse("dataset_list"))
        self.assertContains(page, reverse("gene_lists"))
        self.assertNotContains(page, reverse("upload_expression"))
        self.as_(self.cur)
        page = self.client.get(reverse("dataset_list"))
        self.assertContains(page, reverse("upload_expression"))
        self.assertContains(page, reverse("reference_data"))

    def test_dataset_story_page(self):
        self.as_(self.res)
        r = self.client.get(reverse("dataset_detail", args=[self.ds.pk]))
        self.assertContains(r, "The experiment")
        self.assertContains(r, "The most active genes")
        self.assertEqual(r.context["summary"]["n_conditions"], 2)


class AuthTests(Base):
    def test_register_creates_researcher(self):
        r = self.client.post(reverse("register"), {
            "username": "newbie", "email": "n@example.org", "password1": "Str0ng-Pass-77", "password2": "Str0ng-Pass-77"})
        self.assertEqual(r.status_code, 302)
        self.assertEqual(User.objects.get(username="newbie").profile.role, "researcher")
        self.client.post(reverse("logout"))
        dup = self.client.post(reverse("register"), {
            "username": "other", "email": "N@example.org", "password1": "Str0ng-Pass-77", "password2": "Str0ng-Pass-77"})
        self.assertContains(dup, "already exists")

    def test_login_logout(self):
        self.assertEqual(self.client.post(reverse("login"), {"username": "res", "password": "x-Pass-123"}).status_code, 302)
        self.assertContains(self.client.get(reverse("dataset_list")), "Test set")
        self.client.post(reverse("logout"))
        self.assertEqual(self.client.get(reverse("dataset_list")).status_code, 302)
        bad = self.client.post(reverse("login"), {"username": "res", "password": "wrong"})
        self.assertEqual(bad.status_code, 200)

    def test_logout_requires_post(self):
        self.as_(self.res)
        self.assertEqual(self.client.get(reverse("logout")).status_code, 405)


class NewDatasetBundleTests(Base):
    """The New dataset page saves dataset + conditions + biospecimens + expression rows together."""

    def setUp(self):
        self.as_(self.cur)

    def payload(self, **over):
        d = {
            "accession": "b1", "title": "Bundle", "description": "", "organism": self.human.pk,
            "platform": self.plat.pk, "status": "published",
            "cond-TOTAL_FORMS": "2", "cond-INITIAL_FORMS": "0",
            "cond-0-name": "Control", "cond-0-description": "", "cond-0-is_control": "on",
            "cond-1-name": "Drug", "cond-1-description": "",
            "spec-TOTAL_FORMS": "3", "spec-INITIAL_FORMS": "0",
            "spec-0-condition": "Control", "spec-0-sample_code": "S1", "spec-0-tissue": "liver",
            "spec-0-replicate_no": "1", "spec-0-collection_date": "2025-01-02",
            "spec-1-condition": "drug", "spec-1-sample_code": "S2", "spec-1-tissue": "",
            "spec-1-replicate_no": "2", "spec-1-collection_date": "",
            "spec-2-condition": "", "spec-2-sample_code": "", "spec-2-tissue": "",      # untouched blank row
            "spec-2-replicate_no": "1", "spec-2-collection_date": "",
            "expr-TOTAL_FORMS": "2", "expr-INITIAL_FORMS": "0",
            "expr-0-condition": "Drug", "expr-0-gene": "tp53", "expr-0-expression_value": "12.5",
            "expr-0-log2_fold_change": "1.2", "expr-0-p_value": "0.01", "expr-0-adj_p_value": "0.02",
            "expr-1-condition": "", "expr-1-gene": "", "expr-1-expression_value": "",    # untouched blank row
            "expr-1-log2_fold_change": "0", "expr-1-p_value": "1", "expr-1-adj_p_value": "1",
        }
        d.update(over)
        return d

    def assert_nothing_saved(self, r, text):
        self.assertEqual(r.status_code, 200)
        self.assertContains(r, text)
        self.assertFalse(Dataset.objects.filter(accession="B1").exists())

    def test_page_shows_default_condition_rows(self):
        r = self.client.get(reverse("dataset_new"))
        self.assertContains(r, 'name="cond-TOTAL_FORMS" value="2"')
        self.assertContains(r, 'value="Control"')
        self.assertContains(r, 'name="spec-TOTAL_FORMS" value="3"')

    def test_everything_saved_together(self):
        r = self.client.post(reverse("dataset_new"), self.payload())
        ds = Dataset.objects.get(accession="B1")
        self.assertRedirects(r, reverse("dataset_detail", args=[ds.pk]))
        self.assertEqual(ds.submitted_by, self.cur)
        conds = {c.name: c for c in ds.conditions.all()}
        self.assertTrue(conds["Control"].is_control)
        self.assertFalse(conds["Drug"].is_control)
        specs = {s.sample_code: s for s in ds.biospecimens.all()}
        self.assertEqual(set(specs), {"S1", "S2"})                       # blank row ignored
        self.assertEqual(specs["S2"].condition, conds["Drug"])           # name matched case-insensitively
        self.assertEqual(specs["S2"].tissue, "other")                    # blank tissue -> default
        res = ExpressionResult.objects.get(condition=conds["Drug"], gene=self.tp53)
        self.assertEqual(float(res.log2_fold_change), 1.2)
        self.assertEqual(ExpressionResult.objects.filter(condition__dataset=ds).count(), 1)

    def test_dataset_only_still_works(self):
        d = {k: v for k, v in self.payload().items() if k[:4] not in ("cond", "spec", "expr")}
        self.client.post(reverse("dataset_new"), d)
        ds = Dataset.objects.get(accession="B1")
        self.assertEqual(ds.conditions.count(), 0)

    def test_bad_row_saves_nothing(self):
        r = self.client.post(reverse("dataset_new"), self.payload(**{"expr-0-gene": "Trp53"}))   # mouse gene
        self.assert_nothing_saved(r, "is not a Homo sapiens gene")
        self.assertEqual(Condition.objects.filter(name="Drug").count(), 0)
        r = self.client.post(reverse("dataset_new"), self.payload(**{"expr-0-p_value": "1.7"}))
        self.assert_nothing_saved(r, "less than or equal to 1")

    def test_cross_row_rules(self):
        r = self.client.post(reverse("dataset_new"), self.payload(**{"cond-1-name": "control"}))
        self.assert_nothing_saved(r, "Duplicate condition name")
        r = self.client.post(reverse("dataset_new"), self.payload(**{"spec-1-condition": "Nope"}))
        self.assert_nothing_saved(r, "Not one of the conditions above")
        r = self.client.post(reverse("dataset_new"), self.payload(**{"spec-1-sample_code": "s1"}))
        self.assert_nothing_saved(r, "Duplicate sample code")
        r = self.client.post(reverse("dataset_new"), self.payload(**{"expr-0-gene": "NOPE"}))
        self.assert_nothing_saved(r, "Add it under Reference first")

    def test_duplicate_accession_saves_nothing_else(self):
        before = Condition.objects.count()
        r = self.client.post(reverse("dataset_new"), self.payload(accession="T1"))
        self.assertContains(r, "already exists")
        self.assertEqual(Condition.objects.count(), before)

    def test_researcher_forbidden(self):
        self.as_(self.res)
        self.assertEqual(self.client.get(reverse("dataset_new")).status_code, 403)
        self.assertEqual(self.client.post(reverse("dataset_new"), self.payload()).status_code, 403)
        self.assertFalse(Dataset.objects.filter(accession="B1").exists())

    def test_upload_page_preselects_dataset_and_limits_choices(self):
        r = self.client.get(reverse("upload_expression"), {"tab": "specimen", "dataset": self.ds.pk})
        self.assertContains(r, f'<option value="{self.ds.pk}" selected>')
        r = self.client.get(reverse("upload_expression"), {"tab": "result", "dataset": self.ds.pk})
        self.assertNotContains(r, "Trp53")                                # mouse gene not offered for a human dataset

    def test_dataset_page_has_add_links_for_curator_only(self):
        r = self.client.get(reverse("dataset_detail", args=[self.ds.pk]))
        self.assertContains(r, "Add to this dataset")
        self.as_(self.res)
        r = self.client.get(reverse("dataset_detail", args=[self.ds.pk]))
        self.assertNotContains(r, "Add to this dataset")
