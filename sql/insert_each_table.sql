-- ============================================================================
-- GenePath Explorer - ONE SEPARATE INSERT PER TABLE  (MySQL Workbench, database: genepath)
-- ----------------------------------------------------------------------------
-- * Every numbered block is self-contained: select it and press Ctrl+Enter to run just that block.
--   Parents must exist before children, so run the blocks in numerical order (1 -> 11).
-- * No variables and no INSERT IGNORE: a block finds the ids it needs with a sub-query, and any
--   constraint violation shows up as a real error (that is what you want to demonstrate).
-- * USERS ARE NOT CREATED HERE. auth_user and user_profile are filled only by the website
--   (Register page; a curator is made by editing the user's role in /admin/ -> User profiles, or by
--   `python manage.py createsuperuser`). Blocks 4 and 10 look up YOUR website username - change
--   'YOUR_WEBSITE_USERNAME' (it appears twice) to a user you registered on the site.
-- * Never type the id column (AUTO_INCREMENT). Give every other NOT NULL column a value:
--   '' for empty text, NOW(6) for date-times.
-- * Uses its own demo data (rat, dataset SQL0001), so it does not clash with `seed_demo`.
-- ============================================================================
USE genepath;

-- ============================ 1. organism ===================================
INSERT INTO organism (name, common_name, taxonomy_id)
VALUES ('Rattus norvegicus', 'Rat', 10116);

-- ============================ 2. platform ===================================
-- technology must be one of: RNA-seq, Microarray, scRNA-seq, qPCR
INSERT INTO platform (name, technology, vendor)
VALUES ('Illumina NextSeq 2000', 'RNA-seq', 'Illumina');

-- ============================ 3. gene =======================================
-- unique: ensembl_id, and (organism_id, symbol)
INSERT INTO gene (symbol, ensembl_id, full_name, chromosome, gene_type, organism_id) VALUES
 ('Tp53',   'ENSRNOG9000000001', 'tumor protein p53',                     '10', 'protein_coding', (SELECT id FROM organism WHERE taxonomy_id = 10116)),
 ('Myc',    'ENSRNOG9000000002', 'MYC proto-oncogene',                    '7',  'protein_coding', (SELECT id FROM organism WHERE taxonomy_id = 10116)),
 ('Bax',    'ENSRNOG9000000005', 'BCL2 associated X, apoptosis regulator','1',  'protein_coding', (SELECT id FROM organism WHERE taxonomy_id = 10116)),
 ('Casp3',  'ENSRNOG9000000007', 'caspase 3',                             '16', 'protein_coding', (SELECT id FROM organism WHERE taxonomy_id = 10116));

-- ============================ 4. dataset ====================================
-- status must be 'draft' or 'published'. submitted_by_id is optional (NULL if the username is not found).
INSERT INTO dataset (accession, title, description, status, created_at, submitted_by_id, organism_id, platform_id)
VALUES ('SQL0001', 'Chemical toxicity in rat liver',
        'Rat liver exposed to a toxicant for 48 hours compared with vehicle-treated animals.',
        'published', NOW(6),
        (SELECT id FROM auth_user WHERE username = 'YOUR_WEBSITE_USERNAME'),
        (SELECT id FROM organism WHERE taxonomy_id = 10116),
        (SELECT id FROM platform WHERE name = 'Illumina NextSeq 2000'));

-- ============================ 5. experimental_condition =====================
-- unique: (dataset_id, name)
INSERT INTO experimental_condition (name, description, is_control, dataset_id) VALUES
 ('Vehicle',      'Saline vehicle, 48 h',    1, (SELECT id FROM dataset WHERE accession = 'SQL0001')),
 ('Toxicant 48h', '50 mg/kg toxicant, 48 h', 0, (SELECT id FROM dataset WHERE accession = 'SQL0001'));

-- ============================ 6. biospecimen ================================
-- unique: (dataset_id, sample_code); replicate_no >= 1 (CHECK). The condition must belong to the same dataset.
INSERT INTO biospecimen (sample_code, tissue, replicate_no, collection_date, condition_id, dataset_id)
SELECT v.code, 'liver', v.rep, v.dt, c.id, c.dataset_id
FROM (
  SELECT 'SQL0001-C1-R1' AS code, 'Vehicle'      AS cname, 1 AS rep, '2025-05-05' AS dt UNION ALL
  SELECT 'SQL0001-C1-R2',         'Vehicle',                2,        '2025-05-05'       UNION ALL
  SELECT 'SQL0001-C2-R1',         'Toxicant 48h',           1,        '2025-05-07'       UNION ALL
  SELECT 'SQL0001-C2-R2',         'Toxicant 48h',           2,        '2025-05-07'
) AS v
JOIN experimental_condition c ON c.name = v.cname
 AND c.dataset_id = (SELECT id FROM dataset WHERE accession = 'SQL0001');

-- ============================ 7. expression_result ==========================
-- unique: (condition_id, gene_id); 0 <= p_value <= 1; 0 <= adj_p_value <= 1; expression_value >= 0
INSERT INTO expression_result (expression_value, log2_fold_change, p_value, adj_p_value, condition_id, gene_id)
SELECT v.expr, v.fc, v.p, v.adjp, c.id, g.id
FROM (
  SELECT 'Vehicle' AS cname, 'Tp53' AS sym, 52.300 AS expr, 0.000 AS fc, 1.000000000 AS p, 1.000000000 AS adjp UNION ALL
  SELECT 'Vehicle',          'Myc',          30.200,         0.000,       1.000000000,      1.000000000       UNION ALL
  SELECT 'Vehicle',          'Bax',          21.900,         0.000,       1.000000000,      1.000000000       UNION ALL
  SELECT 'Toxicant 48h',     'Tp53',        140.200,         1.420,       0.000200000,      0.001000000       UNION ALL
  SELECT 'Toxicant 48h',     'Myc',          14.900,        -1.018,       0.015000000,      0.038000000       UNION ALL
  SELECT 'Toxicant 48h',     'Bax',          72.100,         1.719,       0.000100000,      0.000500000       UNION ALL
  SELECT 'Toxicant 48h',     'Casp3',        58.300,         1.712,       0.000100000,      0.000500000
) AS v
JOIN experimental_condition c ON c.name = v.cname
 AND c.dataset_id = (SELECT id FROM dataset WHERE accession = 'SQL0001')
JOIN gene g ON g.symbol = v.sym
 AND g.organism_id = (SELECT id FROM organism WHERE taxonomy_id = 10116);

-- ============================ 8. pathway ====================================
-- unique: code
INSERT INTO pathway (code, name, description, source)
VALUES ('rno04115', 'p53 signaling pathway (rat)',
        'Cell-cycle arrest and apoptosis driven by p53 after DNA damage.', 'KEGG');

-- ============================ 9. gene_pathway (junction: gene <-> pathway) ==
-- unique: (gene_id, pathway_id)
INSERT INTO gene_pathway (role, gene_id, pathway_id)
SELECT v.role, g.id, (SELECT id FROM pathway WHERE code = 'rno04115')
FROM (
  SELECT 'Tp53' AS sym, 'regulator' AS role UNION ALL
  SELECT 'Bax',         'member'             UNION ALL
  SELECT 'Casp3',       'member'
) AS v
JOIN gene g ON g.symbol = v.sym
 AND g.organism_id = (SELECT id FROM organism WHERE taxonomy_id = 10116);

-- ============================ 10. saved_gene_list ===========================
-- owner_id is NOT NULL, so this block fails with error 1048 until 'YOUR_WEBSITE_USERNAME' is a real user.
-- unique: (owner_id, name)
INSERT INTO saved_gene_list (name, notes, is_public, created_at, owner_id)
VALUES ('Rat apoptosis markers', 'Follow-up genes from SQL0001', 1, NOW(6),
        (SELECT id FROM auth_user WHERE username = 'YOUR_WEBSITE_USERNAME'));

-- ============================ 11. saved_gene_list_item (junction: list <-> gene)
-- unique: (gene_list_id, gene_id)
INSERT INTO saved_gene_list_item (added_at, note, gene_id, gene_list_id)
SELECT NOW(6), v.note, g.id,
       (SELECT l.id FROM saved_gene_list l
         JOIN auth_user u ON u.id = l.owner_id
        WHERE l.name = 'Rat apoptosis markers' AND u.username = 'YOUR_WEBSITE_USERNAME')
FROM (
  SELECT 'Bax' AS sym, 'Strong apoptotic induction' AS note UNION ALL
  SELECT 'Casp3',      'Executioner caspase'
) AS v
JOIN gene g ON g.symbol = v.sym
 AND g.organism_id = (SELECT id FROM organism WHERE taxonomy_id = 10116);


-- ============================================================================
-- VERIFY  (run each query on its own and screenshot the result)
-- ============================================================================
-- V1  rows now in each table for this demo data
SELECT 'organism' AS tbl, COUNT(*) AS n FROM organism WHERE taxonomy_id = 10116
UNION ALL SELECT 'platform', COUNT(*) FROM platform WHERE name = 'Illumina NextSeq 2000'
UNION ALL SELECT 'gene', COUNT(*) FROM gene WHERE ensembl_id LIKE 'ENSRNOG9%'
UNION ALL SELECT 'dataset', COUNT(*) FROM dataset WHERE accession = 'SQL0001'
UNION ALL SELECT 'experimental_condition', COUNT(*) FROM experimental_condition WHERE dataset_id IN (SELECT id FROM dataset WHERE accession = 'SQL0001')
UNION ALL SELECT 'biospecimen', COUNT(*) FROM biospecimen WHERE dataset_id IN (SELECT id FROM dataset WHERE accession = 'SQL0001')
UNION ALL SELECT 'expression_result', COUNT(*) FROM expression_result WHERE condition_id IN (SELECT c.id FROM experimental_condition c JOIN dataset d ON d.id = c.dataset_id WHERE d.accession = 'SQL0001')
UNION ALL SELECT 'pathway', COUNT(*) FROM pathway WHERE code = 'rno04115'
UNION ALL SELECT 'gene_pathway', COUNT(*) FROM gene_pathway WHERE pathway_id IN (SELECT id FROM pathway WHERE code = 'rno04115')
UNION ALL SELECT 'saved_gene_list', COUNT(*) FROM saved_gene_list WHERE name = 'Rat apoptosis markers'
UNION ALL SELECT 'saved_gene_list_item', COUNT(*) FROM saved_gene_list_item WHERE gene_list_id IN (SELECT id FROM saved_gene_list WHERE name = 'Rat apoptosis markers');

-- V2  the dataset with organism, platform and submitter (4-table join)
SELECT d.accession, d.title, d.status, o.name AS organism, p.name AS platform, u.username AS submitted_by
FROM dataset d
JOIN organism o ON o.id = d.organism_id
JOIN platform p ON p.id = d.platform_id
LEFT JOIN auth_user u ON u.id = d.submitted_by_id
WHERE d.accession = 'SQL0001';

-- V3  treated-condition results with their pathways (many-to-many)
SELECT g.symbol, er.log2_fold_change, er.p_value, GROUP_CONCAT(pw.name SEPARATOR '; ') AS pathways
FROM expression_result er
JOIN experimental_condition c ON c.id = er.condition_id
JOIN dataset d ON d.id = c.dataset_id AND d.accession = 'SQL0001'
JOIN gene g ON g.id = er.gene_id
LEFT JOIN gene_pathway gp ON gp.gene_id = g.id
LEFT JOIN pathway pw ON pw.id = gp.pathway_id
WHERE c.is_control = 0
GROUP BY g.symbol, er.log2_fold_change, er.p_value
ORDER BY er.log2_fold_change DESC;

-- ============================================================================
-- CONSTRAINT DEMOS  (un-comment ONE statement at a time; each must FAIL - screenshot the error)
-- ============================================================================
-- p-value above 1 -> CHECK constraint chk_pvalue_range (error 4025 on MariaDB, 3819 on MySQL 8)
-- INSERT INTO expression_result (expression_value, log2_fold_change, p_value, adj_p_value, condition_id, gene_id)
--   VALUES (1, 0, 1.5, 1, (SELECT c.id FROM experimental_condition c JOIN dataset d ON d.id=c.dataset_id WHERE d.accession='SQL0001' AND c.name='Vehicle'), (SELECT id FROM gene WHERE ensembl_id='ENSRNOG9000000001'));
-- same gene twice in one condition -> UNIQUE uq_expression_condition_gene (error 1062)
-- INSERT INTO expression_result (expression_value, log2_fold_change, p_value, adj_p_value, condition_id, gene_id)
--   VALUES (1, 0, 0.5, 0.5, (SELECT c.id FROM experimental_condition c JOIN dataset d ON d.id=c.dataset_id WHERE d.accession='SQL0001' AND c.name='Toxicant 48h'), (SELECT id FROM gene WHERE ensembl_id='ENSRNOG9000000001'));
-- child without a parent -> FOREIGN KEY (error 1452)
-- INSERT INTO experimental_condition (name, description, is_control, dataset_id) VALUES ('Orphan', '', 0, 999999);
-- required column missing -> NOT NULL / no default (error 1364 or 1048)
-- INSERT INTO dataset (accession) VALUES ('BAD1');
-- replicate number 0 -> CHECK chk_specimen_replicate_pos
-- INSERT INTO biospecimen (sample_code, tissue, replicate_no, collection_date, condition_id, dataset_id)
--   SELECT 'BAD-R0', 'liver', 0, NULL, c.id, c.dataset_id FROM experimental_condition c WHERE c.name = 'Vehicle' LIMIT 1;

-- ============================================================================
-- CLEAN-UP  (removes everything above; select all lines below, un-comment, run together)
-- ============================================================================
-- DELETE FROM saved_gene_list_item WHERE gene_list_id IN (SELECT id FROM saved_gene_list WHERE name = 'Rat apoptosis markers');
-- DELETE FROM saved_gene_list WHERE name = 'Rat apoptosis markers';
-- DELETE FROM gene_pathway WHERE pathway_id IN (SELECT id FROM pathway WHERE code = 'rno04115');
-- DELETE FROM pathway WHERE code = 'rno04115';
-- DELETE FROM dataset WHERE accession = 'SQL0001';            -- cascades to conditions, biospecimens, expression results
-- DELETE FROM gene WHERE ensembl_id LIKE 'ENSRNOG9%';
-- DELETE FROM platform WHERE name = 'Illumina NextSeq 2000';
-- DELETE FROM organism WHERE taxonomy_id = 10116;
