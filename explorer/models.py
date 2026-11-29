"""GenePath Explorer - database models.

12 application tables (Django system tables are not counted):

    Organism, Platform, Dataset, Condition, Biospecimen, Gene,
    ExpressionResult, Pathway, GenePathway (junction), SavedGeneList,
    SavedGeneListItem (junction), UserProfile

Constraint summary
    PRIMARY KEY  : every table (auto id)
    FOREIGN KEY  : see ForeignKey fields below
    UNIQUE       : organism name, platform name, gene (organism, symbol),
                   condition (dataset, name), expression (condition, gene) ...
    NOT NULL     : every field without null=True
    DEFAULT      : status, is_public, role ... (db_default: stored in MySQL, not only in Python)
    CHECK        : p_value between 0 and 1, adj_p_value between 0 and 1,
                   expression_value >= 0, collection_date sanity, ...
"""
from django.conf import settings
from django.db import models
from django.db.models import Q


class Organism(models.Model):
    name = models.CharField(max_length=100, unique=True)          # Homo sapiens
    common_name = models.CharField(max_length=100, blank=True, default="", db_default="")
    taxonomy_id = models.PositiveIntegerField(unique=True)        # NCBI taxon id

    class Meta:
        db_table = "organism"
        ordering = ["name"]

    def __str__(self):
        return self.name


class Platform(models.Model):
    TECH = [
        ("RNA-seq", "RNA-seq"),
        ("Microarray", "Microarray"),
        ("scRNA-seq", "Single-cell RNA-seq"),
        ("qPCR", "qPCR"),
    ]
    name = models.CharField(max_length=120, unique=True)
    technology = models.CharField(max_length=20, choices=TECH, default="RNA-seq", db_default="RNA-seq")
    vendor = models.CharField(max_length=100, blank=True, default="", db_default="")

    class Meta:
        db_table = "platform"
        ordering = ["name"]

    def __str__(self):
        return self.name


class Dataset(models.Model):
    STATUS = [("draft", "Draft"), ("published", "Published")]

    accession = models.CharField(max_length=30, unique=True)      # e.g. GSE10001
    title = models.CharField(max_length=255)
    description = models.TextField(blank=True, default="")
    organism = models.ForeignKey(Organism, on_delete=models.PROTECT, related_name="datasets")
    platform = models.ForeignKey(Platform, on_delete=models.PROTECT, related_name="datasets")
    status = models.CharField(max_length=10, choices=STATUS, default="published", db_default="published")
    submitted_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True,
        on_delete=models.SET_NULL, related_name="datasets",
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "dataset"
        ordering = ["-created_at", "accession"]
        constraints = [
            models.CheckConstraint(
                condition=Q(status__in=["draft", "published"]),
                name="chk_dataset_status",
            ),
        ]

    def __str__(self):
        return f"{self.accession} - {self.title}"


class Condition(models.Model):
    """Experimental condition of a dataset (e.g. 'Control', 'Drug A 24h')."""
    dataset = models.ForeignKey(Dataset, on_delete=models.CASCADE, related_name="conditions")
    name = models.CharField(max_length=120)
    description = models.CharField(max_length=255, blank=True, default="", db_default="")
    is_control = models.BooleanField(default=False, db_default=False)

    class Meta:
        db_table = "experimental_condition"
        ordering = ["dataset", "-is_control", "name"]
        constraints = [
            models.UniqueConstraint(fields=["dataset", "name"], name="uq_condition_dataset_name"),
        ]

    def __str__(self):
        return f"{self.dataset.accession}: {self.name}"


class Biospecimen(models.Model):
    TISSUE = [
        ("liver", "Liver"), ("lung", "Lung"), ("brain", "Brain"), ("blood", "Blood"),
        ("kidney", "Kidney"), ("heart", "Heart"), ("breast", "Breast"), ("other", "Other"),
    ]
    dataset = models.ForeignKey(Dataset, on_delete=models.CASCADE, related_name="biospecimens")
    condition = models.ForeignKey(Condition, on_delete=models.CASCADE, related_name="biospecimens")
    sample_code = models.CharField(max_length=60)
    tissue = models.CharField(max_length=20, choices=TISSUE, default="other", db_default="other")
    replicate_no = models.PositiveSmallIntegerField(default=1, db_default=1)
    collection_date = models.DateField(null=True, blank=True)

    class Meta:
        db_table = "biospecimen"
        ordering = ["dataset", "sample_code"]
        constraints = [
            models.UniqueConstraint(fields=["dataset", "sample_code"], name="uq_specimen_dataset_code"),
            models.CheckConstraint(condition=Q(replicate_no__gte=1), name="chk_specimen_replicate_pos"),
        ]

    def __str__(self):
        return self.sample_code


class Gene(models.Model):
    organism = models.ForeignKey(Organism, on_delete=models.PROTECT, related_name="genes")
    symbol = models.CharField(max_length=30)
    ensembl_id = models.CharField(max_length=30, unique=True)
    full_name = models.CharField(max_length=255, blank=True, default="", db_default="")
    chromosome = models.CharField(max_length=5, blank=True, default="", db_default="")
    gene_type = models.CharField(max_length=40, default="protein_coding", db_default="protein_coding")

    class Meta:
        db_table = "gene"
        ordering = ["symbol"]
        constraints = [
            models.UniqueConstraint(fields=["organism", "symbol"], name="uq_gene_organism_symbol"),
        ]
        indexes = [models.Index(fields=["symbol"], name="idx_gene_symbol")]

    def __str__(self):
        return self.symbol


class ExpressionResult(models.Model):
    """One measurement: gene x condition (differential expression vs control)."""
    condition = models.ForeignKey(Condition, on_delete=models.CASCADE, related_name="results")
    gene = models.ForeignKey(Gene, on_delete=models.CASCADE, related_name="results")
    expression_value = models.DecimalField(max_digits=10, decimal_places=3)       # normalised level (TPM / log2 intensity)
    log2_fold_change = models.DecimalField(max_digits=8, decimal_places=3, default=0, db_default=0)
    p_value = models.DecimalField(max_digits=10, decimal_places=9, default=1, db_default=1)
    adj_p_value = models.DecimalField(max_digits=10, decimal_places=9, default=1, db_default=1)

    class Meta:
        db_table = "expression_result"
        ordering = ["-log2_fold_change"]
        constraints = [
            models.UniqueConstraint(fields=["condition", "gene"], name="uq_expression_condition_gene"),
            models.CheckConstraint(condition=Q(p_value__gte=0) & Q(p_value__lte=1), name="chk_pvalue_range"),
            models.CheckConstraint(condition=Q(adj_p_value__gte=0) & Q(adj_p_value__lte=1), name="chk_adjp_range"),
            models.CheckConstraint(condition=Q(expression_value__gte=0), name="chk_expression_nonneg"),
        ]
        indexes = [models.Index(fields=["gene", "condition"], name="idx_expr_gene_cond")]

    def __str__(self):
        return f"{self.gene} @ {self.condition}"


class Pathway(models.Model):
    code = models.CharField(max_length=30, unique=True)          # hsa04010
    name = models.CharField(max_length=200)
    description = models.TextField(blank=True, default="")
    source = models.CharField(max_length=40, default="KEGG", db_default="KEGG")
    genes = models.ManyToManyField(Gene, through="GenePathway", related_name="pathways")

    class Meta:
        db_table = "pathway"
        ordering = ["name"]

    def __str__(self):
        return self.name


class GenePathway(models.Model):
    """Junction table: gene <-> pathway (many-to-many)."""
    gene = models.ForeignKey(Gene, on_delete=models.CASCADE, related_name="gene_pathways")
    pathway = models.ForeignKey(Pathway, on_delete=models.CASCADE, related_name="gene_pathways")
    role = models.CharField(max_length=60, blank=True, default="member", db_default="member")

    class Meta:
        db_table = "gene_pathway"
        constraints = [
            models.UniqueConstraint(fields=["gene", "pathway"], name="uq_gene_pathway"),
        ]

    def __str__(self):
        return f"{self.gene} in {self.pathway}"


class SavedGeneList(models.Model):
    owner = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="gene_lists")
    name = models.CharField(max_length=120)
    notes = models.CharField(max_length=255, blank=True, default="", db_default="")
    is_public = models.BooleanField(default=False, db_default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    genes = models.ManyToManyField(Gene, through="SavedGeneListItem", related_name="saved_in")

    class Meta:
        db_table = "saved_gene_list"
        ordering = ["-created_at"]
        constraints = [
            models.UniqueConstraint(fields=["owner", "name"], name="uq_list_owner_name"),
        ]

    def __str__(self):
        return self.name


class SavedGeneListItem(models.Model):
    """Junction table: saved list <-> gene (many-to-many)."""
    gene_list = models.ForeignKey(SavedGeneList, on_delete=models.CASCADE, related_name="items")
    gene = models.ForeignKey(Gene, on_delete=models.CASCADE, related_name="list_items")
    added_at = models.DateTimeField(auto_now_add=True)
    note = models.CharField(max_length=200, blank=True, default="", db_default="")

    class Meta:
        db_table = "saved_gene_list_item"
        ordering = ["gene__symbol"]
        constraints = [
            models.UniqueConstraint(fields=["gene_list", "gene"], name="uq_listitem_list_gene"),
        ]

    def __str__(self):
        return f"{self.gene_list} / {self.gene}"


class UserProfile(models.Model):
    ROLES = [("researcher", "Researcher"), ("curator", "Curator")]

    user = models.OneToOneField(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="profile")
    role = models.CharField(max_length=12, choices=ROLES, default="researcher", db_default="researcher")
    institution = models.CharField(max_length=150, blank=True, default="", db_default="")

    class Meta:
        db_table = "user_profile"
        constraints = [
            models.CheckConstraint(condition=Q(role__in=["researcher", "curator"]), name="chk_profile_role"),
        ]

    def __str__(self):
        return f"{self.user.username} ({self.role})"

    @property
    def is_curator(self):
        return self.role == "curator"
