-- ============================================================================
-- GenePath Explorer - sample INSERT statements for MySQL Workbench
-- Shows how rows are added to each table by hand. The demo data in the project is
-- loaded by Django (explorer/management/commands/seed_demo.py); these statements do
-- the same job in plain SQL for ONE small extra dataset.
--
-- Run the whole file once. It is safe to run in a transaction: the last line is
-- ROLLBACK so nothing is kept. Change ROLLBACK to COMMIT to keep the rows.
-- Django does not add column defaults in MySQL, so every NOT NULL column is listed.
-- ============================================================================
USE genepath;
START TRANSACTION;

-- 1. organism  (parent table, no foreign keys)
INSERT INTO organism (name, common_name, taxonomy_id)
VALUES ('Danio rerio', 'Zebrafish', 7955);

-- 2. platform
INSERT INTO platform (name, technology, vendor)
VALUES ('Illumina HiSeq 4000', 'RNA-seq', 'Illumina');

-- 3. dataset  (FKs: organism_id, platform_id; created_at is NOT NULL)
INSERT INTO dataset (accession, title, description, organism_id, platform_id, status, submitted_by_id, created_at)
VALUES ('DEMO0099', 'Zebrafish heart regeneration (sample insert)', 'Inserted by hand from sql/sample_inserts.sql',
        (SELECT id FROM organism WHERE name = 'Danio rerio'),
        (SELECT id FROM platform WHERE name = 'Illumina HiSeq 4000'),
        'published', (SELECT id FROM auth_user WHERE username = 'curator1'), NOW(6));

-- 4. experimental_condition  (FK: dataset_id)
INSERT INTO experimental_condition (dataset_id, name, description, is_control)
SELECT id, 'Uninjured', 'Control hearts', 1 FROM dataset WHERE accession = 'DEMO0099';
INSERT INTO experimental_condition (dataset_id, name, description, is_control)
SELECT id, 'Injured 3 dpi', 'Three days after injury', 0 FROM dataset WHERE accession = 'DEMO0099';

-- 5. biospecimen  (FKs: dataset_id, condition_id)
INSERT INTO biospecimen (dataset_id, condition_id, sample_code, tissue, replicate_no, collection_date)
SELECT d.id, c.id, 'DEMO0099-C1-R1', 'heart', 1, '2025-03-03'
FROM dataset d JOIN experimental_condition c ON c.dataset_id = d.id
WHERE d.accession = 'DEMO0099' AND c.name = 'Uninjured';
INSERT INTO biospecimen (dataset_id, condition_id, sample_code, tissue, replicate_no, collection_date)
SELECT d.id, c.id, 'DEMO0099-C2-R1', 'heart', 1, '2025-03-06'
FROM dataset d JOIN experimental_condition c ON c.dataset_id = d.id
WHERE d.accession = 'DEMO0099' AND c.name = 'Injured 3 dpi';

-- 6. gene  (FK: organism_id)
INSERT INTO gene (organism_id, symbol, ensembl_id, full_name, chromosome, gene_type)
VALUES ((SELECT id FROM organism WHERE name = 'Danio rerio'), 'tp53', 'ENSDARG9000000001',
        'tumor protein p53', '5', 'protein_coding'),
       ((SELECT id FROM organism WHERE name = 'Danio rerio'), 'myc', 'ENSDARG9000000002',
        'MYC proto-oncogene', '24', 'protein_coding');

-- 7. expression_result  (FKs: condition_id, gene_id; CHECK: p-values between 0 and 1)
INSERT INTO expression_result (condition_id, gene_id, expression_value, log2_fold_change, p_value, adj_p_value)
SELECT c.id, g.id, 55.250, 0.000, 1, 1
FROM experimental_condition c, gene g
WHERE c.name = 'Uninjured' AND c.dataset_id = (SELECT id FROM dataset WHERE accession = 'DEMO0099') AND g.symbol = 'tp53'
  AND g.organism_id = (SELECT id FROM organism WHERE name = 'Danio rerio');
INSERT INTO expression_result (condition_id, gene_id, expression_value, log2_fold_change, p_value, adj_p_value)
SELECT c.id, g.id, 143.900, 1.380, 0.001200000, 0.004500000
FROM experimental_condition c, gene g
WHERE c.name = 'Injured 3 dpi' AND c.dataset_id = (SELECT id FROM dataset WHERE accession = 'DEMO0099') AND g.symbol = 'myc'
  AND g.organism_id = (SELECT id FROM organism WHERE name = 'Danio rerio');

-- 8. pathway + gene_pathway (junction table: many-to-many)
INSERT INTO pathway (code, name, description, source)
VALUES ('dre04115', 'p53 signaling pathway (zebrafish)', 'Sample pathway inserted by hand', 'KEGG-style (demo)');
INSERT INTO gene_pathway (gene_id, pathway_id, role)
SELECT g.id, p.id, 'member' FROM gene g, pathway p
WHERE g.symbol = 'tp53' AND g.ensembl_id = 'ENSDARG9000000001' AND p.code = 'dre04115';

-- 9. user_profile / saved_gene_list / saved_gene_list_item
--    (users are normally created through the website or manage.py; this only adds a list)
INSERT INTO saved_gene_list (owner_id, name, notes, is_public, created_at)
VALUES ((SELECT id FROM auth_user WHERE username = 'researcher1'), 'Zebrafish picks', 'Sample list', 0, NOW(6));
INSERT INTO saved_gene_list_item (gene_list_id, gene_id, added_at, note)
SELECT l.id, g.id, NOW(6), '' FROM saved_gene_list l, gene g
WHERE l.name = 'Zebrafish picks' AND g.ensembl_id = 'ENSDARG9000000001';

-- Verify: one row per table that we touched
SELECT 'organism' t, COUNT(*) n FROM organism WHERE name = 'Danio rerio'
UNION ALL SELECT 'dataset', COUNT(*) FROM dataset WHERE accession = 'DEMO0099'
UNION ALL SELECT 'experimental_condition', COUNT(*) FROM experimental_condition WHERE dataset_id = (SELECT id FROM dataset WHERE accession='DEMO0099')
UNION ALL SELECT 'biospecimen', COUNT(*) FROM biospecimen WHERE sample_code LIKE 'DEMO0099%'
UNION ALL SELECT 'gene', COUNT(*) FROM gene WHERE ensembl_id LIKE 'ENSDARG9%'
UNION ALL SELECT 'expression_result', COUNT(*) FROM expression_result er JOIN gene g ON g.id = er.gene_id WHERE g.ensembl_id LIKE 'ENSDARG9%'
UNION ALL SELECT 'gene_pathway', COUNT(*) FROM gene_pathway WHERE pathway_id = (SELECT id FROM pathway WHERE code='dre04115')
UNION ALL SELECT 'saved_gene_list_item', COUNT(*) FROM saved_gene_list_item i JOIN saved_gene_list l ON l.id = i.gene_list_id WHERE l.name = 'Zebrafish picks';

ROLLBACK;   -- change to COMMIT; to keep these rows
