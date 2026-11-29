"""Load SYNTHETIC demo data (no real patient/institution data).

    python manage.py seed_demo           # load if the database is empty
    python manage.py seed_demo --reset   # wipe application tables first

Gene symbols/names are real-looking for realism, but Ensembl IDs, accessions and
all measurements are made-up placeholders (ENSG9..., DEMO000x).
"""
import random
from datetime import date, timedelta
from decimal import Decimal

from django.contrib.auth.models import User
from django.core.management.base import BaseCommand
from django.db import transaction

from explorer.models import (
    Biospecimen, Condition, Dataset, ExpressionResult, Gene, GenePathway, Organism,
    Pathway, Platform, SavedGeneList, SavedGeneListItem, UserProfile,
)

HUMAN = [
    ("TP53", "tumor protein p53", "17"), ("BRCA1", "BRCA1 DNA repair associated", "17"),
    ("BRCA2", "BRCA2 DNA repair associated", "13"), ("EGFR", "epidermal growth factor receptor", "7"),
    ("KRAS", "KRAS proto-oncogene, GTPase", "12"), ("MYC", "MYC proto-oncogene", "8"),
    ("AKT1", "AKT serine/threonine kinase 1", "14"), ("PTEN", "phosphatase and tensin homolog", "10"),
    ("CDKN1A", "cyclin dependent kinase inhibitor 1A", "6"), ("MDM2", "MDM2 proto-oncogene", "12"),
    ("BAX", "BCL2 associated X, apoptosis regulator", "19"), ("BCL2", "BCL2 apoptosis regulator", "18"),
    ("CASP3", "caspase 3", "4"), ("CASP9", "caspase 9", "1"), ("VEGFA", "vascular endothelial growth factor A", "6"),
    ("HIF1A", "hypoxia inducible factor 1 subunit alpha", "14"), ("TNF", "tumor necrosis factor", "6"),
    ("IL6", "interleukin 6", "7"), ("IL1B", "interleukin 1 beta", "2"), ("NFKB1", "nuclear factor kappa B subunit 1", "4"),
    ("RELA", "RELA proto-oncogene, NF-kB subunit", "11"), ("STAT3", "signal transducer and activator of transcription 3", "17"),
    ("JUN", "Jun proto-oncogene, AP-1 transcription factor subunit", "1"), ("FOS", "Fos proto-oncogene, AP-1 subunit", "14"),
    ("MAPK1", "mitogen-activated protein kinase 1", "22"), ("MAPK3", "mitogen-activated protein kinase 3", "16"),
    ("RAF1", "Raf-1 proto-oncogene, serine/threonine kinase", "3"), ("BRAF", "B-Raf proto-oncogene, serine/threonine kinase", "7"),
    ("MTOR", "mechanistic target of rapamycin kinase", "1"), ("PIK3CA", "phosphatidylinositol-4,5-bisphosphate 3-kinase catalytic subunit alpha", "3"),
    ("CCND1", "cyclin D1", "11"), ("CDK4", "cyclin dependent kinase 4", "12"), ("CDK2", "cyclin dependent kinase 2", "12"),
    ("RB1", "RB transcriptional corepressor 1", "13"), ("E2F1", "E2F transcription factor 1", "20"),
    ("SOD2", "superoxide dismutase 2", "6"), ("CAT", "catalase", "11"), ("GAPDH", "glyceraldehyde-3-phosphate dehydrogenase", "12"),
    ("ACTB", "actin beta", "7"), ("SOCS3", "suppressor of cytokine signaling 3", "17"),
]
MOUSE = [
    ("Trp53", "transformation related protein 53", "11"), ("Brca1", "breast cancer 1, early onset", "11"),
    ("Egfr", "epidermal growth factor receptor", "11"), ("Kras", "Kirsten rat sarcoma viral oncogene homolog", "6"),
    ("Myc", "myelocytomatosis oncogene", "15"), ("Akt1", "thymoma viral proto-oncogene 1", "12"),
    ("Pten", "phosphatase and tensin homolog", "19"), ("Tnf", "tumor necrosis factor", "17"),
    ("Il6", "interleukin 6", "5"), ("Stat3", "signal transducer and activator of transcription 3", "11"),
    ("Vegfa", "vascular endothelial growth factor A", "17"), ("Hif1a", "hypoxia inducible factor 1, alpha subunit", "12"),
    ("Casp3", "caspase 3", "8"), ("Sod2", "superoxide dismutase 2, mitochondrial", "17"),
    ("Actb", "actin, beta", "5"), ("Gapdh", "glyceraldehyde-3-phosphate dehydrogenase", "6"),
]
PATHWAYS = [
    ("hsa04115", "p53 signaling pathway", "Cell-cycle arrest and apoptosis driven by p53 in response to DNA damage.",
     ["TP53", "MDM2", "CDKN1A", "BAX", "CASP3", "CASP9", "CCND1", "CDK4", "CDK2", "RB1", "PTEN"]),
    ("hsa04210", "Apoptosis", "Programmed cell death through intrinsic and extrinsic caspase cascades.",
     ["BAX", "BCL2", "CASP3", "CASP9", "TP53", "TNF", "NFKB1", "RELA", "AKT1"]),
    ("hsa04010", "MAPK signaling pathway", "Kinase cascade relaying growth-factor signals to the nucleus.",
     ["EGFR", "KRAS", "RAF1", "BRAF", "MAPK1", "MAPK3", "JUN", "FOS", "MYC", "TP53", "TNF", "IL1B"]),
    ("hsa04151", "PI3K-Akt signaling pathway", "Survival and growth signalling through PI3K, AKT and mTOR.",
     ["EGFR", "KRAS", "PIK3CA", "AKT1", "PTEN", "MTOR", "TP53", "MDM2", "BCL2", "VEGFA", "MYC", "CCND1"]),
    ("hsa04110", "Cell cycle", "Control of progression through G1, S, G2 and M phases.",
     ["CCND1", "CDK4", "CDK2", "RB1", "E2F1", "TP53", "MYC", "CDKN1A", "MDM2"]),
    ("hsa04668", "TNF signaling pathway", "Inflammatory and survival signalling downstream of TNF.",
     ["TNF", "IL6", "IL1B", "NFKB1", "RELA", "JUN", "FOS", "CASP3", "MAPK1", "MAPK3", "SOCS3"]),
    ("hsa04066", "HIF-1 signaling pathway", "Transcriptional response to low oxygen.",
     ["HIF1A", "VEGFA", "AKT1", "MTOR", "EGFR", "IL6", "STAT3", "PIK3CA", "MAPK1", "MAPK3"]),
    ("hsa04630", "JAK-STAT signaling pathway", "Cytokine receptor signalling through JAK kinases and STAT factors.",
     ["IL6", "STAT3", "SOCS3", "AKT1", "MYC", "CCND1", "BCL2", "PIK3CA"]),
]
DATASETS = [
    # accession, title, organism, platform idx, tissue, status, conditions(name, desc, control)
    ("DEMO0001", "Hypoxia response in lung epithelial cells", "human", 0, "lung", "published",
     [("Normoxia", "21% O2, 24 h", True), ("Hypoxia 6h", "1% O2, 6 h", False), ("Hypoxia 24h", "1% O2, 24 h", False)]),
    ("DEMO0002", "Doxorubicin treatment of breast cancer cells", "human", 1, "breast", "published",
     [("Vehicle", "DMSO control", True), ("Dox 1uM", "1 uM doxorubicin, 24 h", False), ("Dox 5uM", "5 uM doxorubicin, 24 h", False)]),
    ("DEMO0003", "Cytokine stimulation of hepatocytes", "human", 0, "liver", "published",
     [("Untreated", "Serum-free baseline", True), ("TNF 4h", "10 ng/ml TNF, 4 h", False), ("IL6 4h", "20 ng/ml IL-6, 4 h", False)]),
    ("DEMO0004", "Glioma versus normal brain tissue", "human", 2, "brain", "published",
     [("Normal brain", "Non-tumour tissue", True), ("Glioma", "Grade IV tumour tissue", False)]),
    ("DEMO0005", "EGFR inhibitor response in lung adenocarcinoma (unreviewed)", "human", 0, "lung", "draft",
     [("Vehicle", "DMSO", True), ("EGFRi 48h", "Inhibitor, 48 h", False)]),
    ("DEMO0006", "Mouse liver on a high-fat diet", "mouse", 0, "liver", "published",
     [("Chow", "Standard chow", True), ("HFD 8wk", "High-fat diet 8 weeks", False), ("HFD 16wk", "High-fat diet 16 weeks", False)]),
    ("DEMO0007", "Mouse kidney ischemia-reperfusion injury", "mouse", 1, "kidney", "published",
     [("Sham", "Sham surgery", True), ("IRI 24h", "Ischemia-reperfusion, 24 h", False)]),
    ("DEMO0008", "Mouse heart pressure overload", "mouse", 0, "heart", "published",
     [("Sham", "Sham surgery", True), ("TAC 2wk", "Aortic banding, 2 weeks", False), ("TAC 4wk", "Aortic banding, 4 weeks", False)]),
]


def d(x, places):
    return Decimal(str(round(x, places))).quantize(Decimal(1).scaleb(-places))


class Command(BaseCommand):
    help = "Load synthetic demo data."

    def add_arguments(self, parser):
        parser.add_argument("--reset", action="store_true", help="Delete existing application data first.")

    @transaction.atomic
    def handle(self, *args, **opts):
        if opts["reset"]:
            for m in (SavedGeneListItem, SavedGeneList, GenePathway, Pathway, ExpressionResult, Biospecimen,
                      Condition, Dataset, Gene, Platform, Organism, UserProfile):
                m.objects.all().delete()
            User.objects.filter(username__in=["curator1", "researcher1"]).delete()
        elif Organism.objects.exists():
            self.stdout.write("Data already present - use --reset to reload.")
            return

        rnd = random.Random(42)
        human = Organism.objects.create(name="Homo sapiens", common_name="Human", taxonomy_id=9606)
        mouse = Organism.objects.create(name="Mus musculus", common_name="Mouse", taxonomy_id=10090)
        org = {"human": human, "mouse": mouse}
        platforms = [
            Platform.objects.create(name="Illumina NovaSeq 6000", technology="RNA-seq", vendor="Illumina"),
            Platform.objects.create(name="Affymetrix Human Genome U133 Plus 2.0", technology="Microarray", vendor="Affymetrix"),
            Platform.objects.create(name="10x Genomics Chromium", technology="scRNA-seq", vendor="10x Genomics"),
            Platform.objects.create(name="TaqMan qPCR Array", technology="qPCR", vendor="Thermo Fisher"),
        ]

        genes = {"human": {}, "mouse": {}}
        for i, (sym, name, chrom) in enumerate(HUMAN, start=1):
            genes["human"][sym] = Gene.objects.create(
                organism=human, symbol=sym, full_name=name, chromosome=chrom, ensembl_id=f"ENSG9{i:010d}")
        for i, (sym, name, chrom) in enumerate(MOUSE, start=1):
            genes["mouse"][sym] = Gene.objects.create(
                organism=mouse, symbol=sym, full_name=name, chromosome=chrom, ensembl_id=f"ENSMUSG9{i:010d}")

        for code, name, desc, members in PATHWAYS:
            p = Pathway.objects.create(code=code, name=name, description=desc, source="KEGG-style (demo)")
            for sym in members:
                GenePathway.objects.create(gene=genes["human"][sym], pathway=p,
                                           role="regulator" if sym in ("TP53", "PTEN", "RB1") else "member")

        curator = User.objects.create_user("curator1", "curator1@example.org", "Demo@12345")
        researcher = User.objects.create_user("researcher1", "researcher1@example.org", "Demo@12345")
        UserProfile.objects.create(user=curator, role="curator", institution="Demo Genomics Core")
        UserProfile.objects.create(user=researcher, role="researcher", institution="Demo University")

        start = date(2025, 1, 6)
        n_results = 0
        for acc, title, o, plat, tissue, status, conds in DATASETS:
            ds = Dataset.objects.create(
                accession=acc, title=title, organism=org[o], platform=platforms[plat], status=status,
                description=f"Synthetic demonstration dataset. {len(conds)} conditions, three replicates each.",
                submitted_by=curator)
            glist = list(genes[o].values())
            for ci, (cname, cdesc, ctrl) in enumerate(conds, start=1):
                c = Condition.objects.create(dataset=ds, name=cname, description=cdesc, is_control=ctrl)
                for r in range(1, 4):
                    Biospecimen.objects.create(
                        dataset=ds, condition=c, sample_code=f"{acc}-C{ci}-R{r}", tissue=tissue,
                        replicate_no=r, collection_date=start + timedelta(days=7 * ci + r))
                rows = []
                for g in glist:
                    base = rnd.lognormvariate(3.2, 1.0)
                    if ctrl:
                        fc, p = rnd.gauss(0, 0.05), Decimal("1.000000000")
                        adj = Decimal("1.000000000")
                    else:
                        fc = rnd.gauss(0, 1.3)
                        strength = min(abs(fc) / 3, 1)
                        praw = max(1e-9, min(1.0, rnd.random() ** (1 + 5 * strength)))
                        p = d(praw, 9)
                        adj = d(min(1.0, praw * 3), 9)
                    rows.append(ExpressionResult(
                        condition=c, gene=g, expression_value=d(base * (2 ** fc if not ctrl else 1), 3),
                        log2_fold_change=d(fc, 3), p_value=p, adj_p_value=adj))
                ExpressionResult.objects.bulk_create(rows)
                n_results += len(rows)

        hum = genes["human"]
        lst = SavedGeneList.objects.create(owner=researcher, name="Apoptosis candidates", notes="From p53 / apoptosis pathways")
        for s in ("TP53", "BAX", "BCL2", "CASP3", "CASP9"):
            SavedGeneListItem.objects.create(gene_list=lst, gene=hum[s])
        lst2 = SavedGeneList.objects.create(owner=researcher, name="Hypoxia hits", notes="Follow-up for DEMO0001")
        for s in ("HIF1A", "VEGFA"):
            SavedGeneListItem.objects.create(gene_list=lst2, gene=hum[s])

        self.stdout.write(self.style.SUCCESS(
            f"Seeded: {Organism.objects.count()} organisms, {Gene.objects.count()} genes, "
            f"{Dataset.objects.count()} datasets, {n_results} expression results, "
            f"{Pathway.objects.count()} pathways. Logins: curator1 / researcher1 (Demo@12345)"))
