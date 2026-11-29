-- ============================================================================
-- GenePath Explorer - SQL queries for MySQL Workbench   (database: genepath)
-- Run ONE query at a time (select it, then Ctrl+Enter) and screenshot the result.
-- Table names are the db_table names from explorer/models.py.
-- Do not change the table structure here: Django migrations manage the schema.
-- ============================================================================
USE genepath;

-- ----------------------------------------------------------------------------
-- Q1  SELECT - retrieve all records from a table
-- Purpose: list every gene stored in the repository.
-- ----------------------------------------------------------------------------
SELECT * FROM gene;

-- ----------------------------------------------------------------------------
-- Q2  WHERE - filter with a condition
-- Purpose: significantly up-regulated results (log2FC >= 2 and p < 0.01).
-- ----------------------------------------------------------------------------
SELECT id, condition_id, gene_id, log2_fold_change, p_value
FROM expression_result
WHERE log2_fold_change >= 2 AND p_value < 0.01;

-- ----------------------------------------------------------------------------
-- Q3  ORDER BY / DISTINCT - sort and unique values
-- Purpose: which tissues appear in the biospecimens, and the 5 most recent samples.
-- ----------------------------------------------------------------------------
SELECT DISTINCT tissue FROM biospecimen ORDER BY tissue;

SELECT sample_code, tissue, collection_date
FROM biospecimen
ORDER BY collection_date DESC, sample_code
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Q4  Aggregate functions - COUNT, AVG, MIN, MAX
-- Purpose: overall summary of the measurements table.
-- ----------------------------------------------------------------------------
SELECT COUNT(*)                         AS total_measurements,
       ROUND(AVG(expression_value), 2)  AS avg_expression,
       MIN(log2_fold_change)            AS min_log2fc,
       MAX(log2_fold_change)            AS max_log2fc
FROM expression_result;

-- ----------------------------------------------------------------------------
-- Q5  GROUP BY - summarise by category
-- Purpose: number of genes per organism and per chromosome.
-- ----------------------------------------------------------------------------
SELECT o.name AS organism, COUNT(*) AS gene_count
FROM gene g
JOIN organism o ON o.id = g.organism_id
GROUP BY o.name;

-- ----------------------------------------------------------------------------
-- Q6  HAVING - filter grouped results
-- Purpose: genes with at least 5 significant (p < 0.05) measurements.
-- ----------------------------------------------------------------------------
SELECT g.symbol, COUNT(*) AS significant_hits
FROM expression_result er
JOIN gene g ON g.id = er.gene_id
WHERE er.p_value < 0.05
GROUP BY g.symbol
HAVING COUNT(*) >= 5
ORDER BY significant_hits DESC;

-- ----------------------------------------------------------------------------
-- Q7  INNER JOIN - related records from two tables
-- Purpose: each dataset with its organism.
-- ----------------------------------------------------------------------------
SELECT d.accession, d.title, o.name AS organism
FROM dataset d
INNER JOIN organism o ON o.id = d.organism_id
ORDER BY d.accession;

-- ----------------------------------------------------------------------------
-- Q8  JOIN of 3 tables (and more)
-- Purpose: top 10 most strongly up-regulated results with gene, condition and dataset.
-- ----------------------------------------------------------------------------
SELECT d.accession, c.name AS condition_name, g.symbol, er.log2_fold_change, er.p_value
FROM expression_result er
JOIN experimental_condition c ON c.id = er.condition_id
JOIN dataset d               ON d.id = c.dataset_id
JOIN gene g                  ON g.id = er.gene_id
WHERE c.is_control = 0
ORDER BY er.log2_fold_change DESC
LIMIT 10;

-- Many-to-many through the junction table gene_pathway:
SELECT p.name AS pathway, g.symbol
FROM pathway p
JOIN gene_pathway gp ON gp.pathway_id = p.id
JOIN gene g          ON g.id = gp.gene_id
WHERE p.code = 'hsa04115'
ORDER BY g.symbol;

-- ----------------------------------------------------------------------------
-- Q9  LEFT JOIN - find unmatched records
-- Purpose: genes that are NOT mapped to any pathway (all mouse genes plus a few human
--          housekeeping / DNA-repair genes in the demo data).
-- ----------------------------------------------------------------------------
SELECT g.symbol, o.name AS organism
FROM gene g
JOIN organism o         ON o.id = g.organism_id
LEFT JOIN gene_pathway gp ON gp.gene_id = g.id
WHERE gp.id IS NULL
ORDER BY o.name, g.symbol;

-- ----------------------------------------------------------------------------
-- Q10 Subquery - nested SELECT
-- Purpose: measurements whose expression is above the overall average.
-- ----------------------------------------------------------------------------
SELECT g.symbol, er.expression_value
FROM expression_result er
JOIN gene g ON g.id = er.gene_id
WHERE er.expression_value > (SELECT AVG(expression_value) FROM expression_result)
ORDER BY er.expression_value DESC
LIMIT 10;

-- IN subquery: datasets that define at least one control condition
SELECT accession, title
FROM dataset
WHERE id IN (SELECT dataset_id FROM experimental_condition WHERE is_control = 1);

-- ----------------------------------------------------------------------------
-- Q11 INSERT - add a test record and verify it
-- (run the whole block, then ROLLBACK keeps the demo data clean)
-- ----------------------------------------------------------------------------
START TRANSACTION;
INSERT INTO platform (name, technology, vendor) VALUES ('Test Platform', 'qPCR', 'Demo Vendor');
SELECT * FROM platform WHERE name = 'Test Platform';
ROLLBACK;   -- undoes the test row so the demo data stays clean (use COMMIT; instead to keep it)

-- ----------------------------------------------------------------------------
-- Q12 UPDATE / DELETE - modify and delete test data, then verify
-- Take a backup first:  mysqldump -u root -p genepath > genepath_backup.sql
-- ----------------------------------------------------------------------------
START TRANSACTION;
UPDATE platform SET vendor = 'Updated Vendor' WHERE name = 'Test Platform';
SELECT name, vendor FROM platform WHERE name = 'Test Platform';
DELETE FROM platform WHERE name = 'Test Platform';
SELECT COUNT(*) AS remaining FROM platform WHERE name = 'Test Platform';
ROLLBACK;

-- ============================================================================
-- DDL / DML concepts that do NOT alter Django-managed tables
-- ============================================================================

-- VIEW (virtual table): significant results with readable names
CREATE OR REPLACE VIEW v_significant_results AS
SELECT d.accession, c.name AS condition_name, g.symbol, er.log2_fold_change, er.p_value
FROM expression_result er
JOIN experimental_condition c ON c.id = er.condition_id
JOIN dataset d ON d.id = c.dataset_id
JOIN gene g ON g.id = er.gene_id
WHERE er.p_value < 0.05 AND ABS(er.log2_fold_change) >= 1;

SELECT * FROM v_significant_results ORDER BY ABS(log2_fold_change) DESC LIMIT 10;

-- DROP VIEW v_significant_results;   -- clean-up when finished

-- TEMPORARY TABLE (exists only in this session; separate from the real schema)
CREATE TEMPORARY TABLE tmp_hits AS
SELECT gene_id, COUNT(*) AS n FROM expression_result WHERE p_value < 0.01 GROUP BY gene_id;
SELECT g.symbol, t.n FROM tmp_hits t JOIN gene g ON g.id = t.gene_id ORDER BY t.n DESC LIMIT 5;
DROP TEMPORARY TABLE tmp_hits;

-- Constraint demonstration: this INSERT must FAIL (CHECK chk_pvalue_range: p-value must be 0..1)
-- INSERT INTO expression_result (condition_id, gene_id, expression_value, log2_fold_change, p_value, adj_p_value)
-- VALUES (1, 1, 5, 0, 1.5, 1);        -- ERROR 3819: Check constraint 'chk_pvalue_range' is violated.

-- Constraint demonstration: UNIQUE (condition_id, gene_id) - duplicate measurement is rejected
-- INSERT INTO expression_result (condition_id, gene_id, expression_value, log2_fold_change, p_value, adj_p_value)
-- SELECT condition_id, gene_id, 1, 0, 0.5, 0.5 FROM expression_result LIMIT 1;   -- ERROR 1062: Duplicate entry

-- Foreign key demonstration: deleting an organism that still has genes is blocked
-- DELETE FROM organism WHERE name = 'Homo sapiens';   -- ERROR 1451: Cannot delete or update a parent row

-- Inspect the schema
SHOW CREATE TABLE expression_result;
DESCRIBE dataset;
SELECT table_name, constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_schema = 'genepath' AND table_name IN
      ('expression_result','gene','dataset','experimental_condition','biospecimen','gene_pathway')
ORDER BY table_name, constraint_type;
