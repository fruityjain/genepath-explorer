# GenePath Explorer - Gene Expression & Pathway Explorer

A database-driven web application (Django + **MySQL**) where researchers browse gene-expression datasets,
search genes, view linked pathways, save genes into personal lists and export them as CSV. Curators upload and
manage datasets, conditions, biospecimens, expression rows and pathway mappings.

Built for the combined **DBMS + Full Stack** project: Django models/ModelForms/ORM, migrations, MySQL with
PK/FK/UNIQUE/NOT NULL/DEFAULT/CHECK constraints, role-based access, AJAX with the Fetch API, CSRF protection.

> The guidelines mention SQLite + DB Browser; this version uses **MySQL + MySQL Workbench** instead (as requested).
> Everything else (12 queries, ER diagram, normalization, roles, AJAX) is unchanged.

## Requirements
* Python 3.10+
* MySQL Server 8.0.16+ (CHECK constraints are enforced from 8.0.16) and MySQL Workbench
* Django 5.2 LTS (Django 6 needs MySQL 8.4+)
* No `db.sqlite3` is used anywhere: the database is MySQL, and `sql/genepath_dump.sql` is the portable copy of it for submission

## Setup

```bash
# 1. create the database and a user (run in MySQL Workbench or the mysql shell as root)
CREATE DATABASE genepath CHARACTER SET utf8mb4;
CREATE USER 'genepath_user'@'localhost' IDENTIFIED BY 'GenePath@123';
GRANT ALL PRIVILEGES ON genepath.* TO 'genepath_user'@'localhost';
GRANT ALL PRIVILEGES ON test_genepath.* TO 'genepath_user'@'localhost';   -- lets `manage.py test` work

# 2. install dependencies
python -m venv venv && source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r requirements.txt

# 3. create tables (Django migrations) and load synthetic demo data
python manage.py migrate
python manage.py seed_demo

# 4. run
python manage.py runserver
```

Open http://127.0.0.1:8000/. Database settings live in `config/settings.py` and can be overridden with the
environment variables `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT`.

**Driver note:** the project uses the pure-Python `PyMySQL` driver (`config/__init__.py` registers it with Django), so nothing needs compiling on Windows. `cryptography` is required for MySQL 8's default `caching_sha2_password` login.

**Shortcut (no Python needed for the data):** instead of step 3 you can import `sql/genepath_dump.sql` in MySQL Workbench
(*Server -> Data Import -> Import from Self-Contained File*, target schema `genepath`). It contains the tables, constraints and
synthetic demo rows. Later changes to models must still go through `makemigrations` / `migrate`.
### Demo credentials for local testing only (synthetic data). Change them before any public deployment.
### Demo logins (change before deploying!)
| User | Password | Role |
|---|---|---|
| `curator1` | `Demo@12345` | Curator (upload, edit, delete data; add/edit reference data) |
| `researcher1` | `Demo@12345` | Researcher (browse, search, personal lists) |

New users who register become researchers. To promote one, change `role` in `user_profile` (or via `/admin/`).
Create an admin with `python manage.py createsuperuser` (superusers count as curators).

## Pages
| Template | URL | Who |
|---|---|---|
| `home.html` (About) | `/` | public landing page shown before login |
| `login.html` | `/login/` | everyone |
| `dataset_list.html` | `/datasets/` | filter by organism, platform, condition, text |
| `dataset_detail.html` | `/datasets/<id>/` | conditions, biospecimens, top expressed genes |
| `gene_search.html` | `/genes/` | symbol/ID search, log2FC and p-value filters, linked pathways, save gene (AJAX) |
| `pathway_detail.html` | `/pathways/<id>/` | member genes via `gene_pathway`; curators map/unmap genes |
| `gene_lists.html` | `/lists/` | create/rename/delete lists, add/remove genes (AJAX), CSV export |
| `upload_expression.html` | `/curator/upload/` | curator only: forms + bulk CSV |
| `reference_data.html` | `/reference/` | curator only: organisms, platforms, genes |
| extras | register, pathway list, edit/delete confirmations, 403 page | |

## Verify in MySQL Workbench (DBMS marks)
1. Connect to `127.0.0.1:3306` as `genepath_user` and open schema **genepath**.
2. Inspect the 12 application tables and their rows (right-click a table -> *Select Rows*).
3. Open `sql/queries.sql`, run the queries **one at a time** (select, Ctrl+Enter) and screenshot each result.
4. *Database -> Reverse Engineer* gives a Workbench EER diagram you can compare with the ER diagram in the separate database report.
5. Back up first: `mysqldump -u genepath_user -p genepath > backup.sql`. Do not alter Django-managed tables by hand.

## Tests
```bash
python manage.py test explorer      # 46 tests, run against a throw-away MySQL database test_genepath
```

## Database files
* `sql/genepath_dump.sql` - the complete MySQL database (structure, constraints, sample data); import it in Workbench with *Server -> Data Import*
* `sql/queries.sql` - the 12 required query types plus DDL/DML demos
* `sql/sample_inserts.sql` - hand-written INSERTs for every table (rolled back by default)
* `sql/insert_each_table.sql` - one separate INSERT per table (users are created only through the website), verify queries, constraint demos and clean-up
* The ER diagram, normalization, flow chart and screenshots are in the separate database report (not part of this repository).

**Adding data on the website (curator):** *Datasets -> + New dataset* takes the dataset, its conditions, biospecimens and expression rows on one page and saves them in one transaction. Later additions: the buttons at the top of each dataset page.

## Security notes
CSRF tokens on every form and on AJAX calls, server-side role checks (403 for researchers on curator URLs),
users can only see their own lists, passwords hashed by Django, logout is POST-only, uploads validated and
rejected as a whole if any row is invalid. Set `DJANGO_DEBUG=0`, a real `DJANGO_SECRET_KEY` and
`DJANGO_ALLOWED_HOSTS` in production.

## Deployment
MySQL needs a hosted database (e.g. PythonAnywhere's MySQL, Railway, Aiven). Point the `DB_*` variables at it, run
`python manage.py migrate && python manage.py collectstatic`, and serve with gunicorn (`Procfile` included).
Note: static files in production need a static server or WhiteNoise.

## Suggested Git history
```bash
git init && git add . && git commit -m "Initial Django project and MySQL settings"
# then commit logically: models+migration, forms+views, templates+static, seed data, tests, SQL+docs
```

## Synthetic data
All data is synthetic. Gene symbols are real-looking names but Ensembl IDs (`ENSG9...`), accessions (`DEMO000x`)
and every measurement are placeholders - not real research results.
