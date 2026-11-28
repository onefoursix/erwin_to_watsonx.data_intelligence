---
name: pdm-model-export
description: Open a SAP PowerDesigner physical data model (.pdm file) without PowerDesigner installed and export it - an interactive entity-relationship viewer page with every table, column, key, reference and view and the model's metadata (comments, logical names, business terms, packages and diagrams as subject areas, extended attributes, owners, lists of values, domains, business rules, suggested classifications), plus one JSON file with all that metadata and SQL scripts (PostgreSQL, SQL Server and/or Databricks) that create the model's tables, keys, foreign keys, descriptions and views. Use this whenever someone wants to open, view, diagram, browse or "see what's in" a PowerDesigner / Sybase PowerDesigner .pdm model, wants DDL or a database schema from it, wants its metadata exported, or wants to load a PowerDesigner model into watsonx.data intelligence (this is step 1; wxdi-metadata-import and erwin-wxdi-governance follow, unchanged).
---

# PowerDesigner model export: viewer, metadata JSON, SQL

The PowerDesigner counterpart of **erwin-model-export**. It writes the same files in the same formats, so the next two skills work on a PowerDesigner model as they are:

1. **pdm-model-export** (this one): read the `.pdm` file, show it, export its metadata and SQL.
2. **wxdi-metadata-import**: create the tables and views in a database and import them into a wxdi project, with or without lineage.
3. **erwin-wxdi-governance**: the model's glossary in wxdi: categories, business terms, publishing, catalog, term assignments, classifications. Despite its name it reads any `metadata.json` this skill or the erwin one writes.

It reads the XML form of a `.pdm` (PowerDesigner's default) with only Python 3: no PowerDesigner, no license, no Windows. A binary `.pdm` must be re-saved from PowerDesigner as *Physical Data Model (XML)*; the script says so if it gets one. Conceptual (`.cdm`) and logical (`.ldm`) models aren't read: generate the PDM first.

## 1. Ask which model

Ask for the **name of the model** if the user hasn't given it: the name people know it by. It becomes the root glossary category and the catalog name later, so use the user's spelling and case. Then find the file:

| Model | File | Notes |
|---|---|---|
| PhDRegistration | `~/Documents/My Models/PowerDesigner samples/Physicaldata.pdm` | MySQL 5.0 target; 12 tables, 10 views (4 broken in the model), 13 domains, lists of values, 2 diagrams |
| ProjectManagement | `~/Documents/My Models/PowerDesigner samples/project.pdm` | SQL Anywhere 11 target; 11 tables, 4 business rules, 3 diagrams |
| WebLibrary | `~/Documents/My Models/PowerDesigner samples/WebLibraryDatabase.pdm` | 3 tables; keys and references only |

The three samples are PowerDesigner 15.3 example models (from the GPL-2.0 `petjiang/PDMHandler` repository on GitHub), for testing. If the name isn't in the table, look in `~/Documents/My Models/` for a matching `.pdm`, and ask for the path if there is none. When you publish a new model's viewer, add a row here.

Also settle the **schema** (default: the name in snake case) and the **SQL dialect** (`postgres`, `sqlserver`, `databricks`, `both` = postgres + sqlserver, the default, or `all`). Ask which database the user will create the tables in; if they don't know yet, write both. The model's own target DBMS (in `metadata.json` as `target_dbms`) doesn't limit this.

## 2. Export

```bash
python3 -I <skill-dir>/scripts/export_model.py MODEL.pdm --name PhDRegistration [--schema phdregistration] [--dialect both]
```

It writes into `work/<schema>/` in the project home (the folder with `.env` and `work/`, found by walking up from the skill; `ERWIN_WXDI_HOME` overrides it, or pass `--out-dir`):

| File | Contents |
|---|---|
| `<schema>.metadata.json` | erwin-model-export's format (`format: erwin-model-export/1`, `source_tool: PowerDesigner`): tables with columns, data types, mandatory flags, domains, keys and comments; references; the views the SQL creates, with their sources, joins and columns; domains with their value lists; and `glossary`: categories, terms, term assignments, classification suggestions, reference data, custom properties. PowerDesigner extras: `business_rules` (name, type, definition, expression, the tables and columns they're attached to), `views_not_created` (with why), `target_dbms` |
| `<schema>.postgres.sql`, `.sqlserver.sql` | `CREATE SCHEMA`, tables (NOT NULL for mandatory columns), primary and alternate keys (unique indexes count as alternate keys), foreign keys, comments as descriptions, all in one transaction. Then the views, after the commit, each on its own: Postgres wraps each in a `DO` block that turns a failure into a warning, SQL Server in `TRY/CATCH` that prints it. So a view the database rejects doesn't undo the tables, and `wxdi-metadata-import deploy` still works |
| `<schema>.databricks.sql` | The same for Databricks Unity Catalog, as in the erwin skill. Views can't be guarded there: a rejected one may stop the script at that point, after the tables |
| `<Name>.diagram.html` | The viewer page |

The command prints a summary per output and the parser's notes. Pass the notes on, especially views not created.

## 3. Show the viewer

Publish `<Name>.diagram.html` with the Artifact tool, exactly as for erwin models (a complete page; republish to the same URL when the model is in the table). It's the erwin viewer, so the same explanation applies (diagram, markers, inspector, filters), with these differences:
- **Layout** comes from the model's own PowerDesigner diagram (the one showing the most tables), scaled and spaced so boxes don't overlap. `--layout auto` ignores it; a hand-tuned `assets/layouts/<model file stem>.json` overrides it (`scripts/pdm_diagram.py MODEL.pdm --save-layout FILE.json` writes one to edit).
- **Relationship labels** are the references' parent and child role names, when the model has them.
- **Subject areas** are the model's packages and its diagrams that show part of the model. A diagram showing every table (a "main" diagram) isn't one.
- **Custom properties** are table owners and the values of extended attributes from the model's own extensions. Attributes from the DBMS definition and PowerDesigner's built-in extensions are tool settings and are left out.
- Views the SQL doesn't create aren't drawn.

## 4. Review before anyone uses the SQL or the glossary

- **Views:** PowerDesigner keeps each view as the SQL query written for the model's target database. The script checks every table and `alias.column` in it against the model and qualifies tables with the schema. A view that names something the model doesn't have (common in older models: renamed tables or columns) is **not created**; its original SQL is in the script as a comment, and the reason in the notes and `views_not_created`. The rest is translated lightly: `as 'Name'` aliases become identifiers (snake case), `ucase`/`lcase`/`ifnull` become standard functions, boolean columns compared with 0/1 use `false`/`true` in Postgres and `true`/`false` become 1/0 in SQL Server, and ORDER BY is dropped where it isn't allowed (any SQL Server view; before a UNION). Anything else database-specific is left as written; that's why views are guarded. Tell the user which views were skipped and offer to fix their SQL with them.
- **Business terms** come from the table and column **names** (PowerDesigner's Name, not the Code) and **comments** (or the plain text of the Description). A foreign key column takes its parent column's term. PowerDesigner glossary links aren't read; if the model has none, terms are only as good as the names. Most sample models have few comments, so most terms have no definition.
- **Lists of values** become reference data: one set per domain, plus one per column that has its own list.
- **Business rules** are only in `metadata.json`, not in the SQL. Validation rules with a server expression are candidates for wxdi data quality rules (the **wxdi-dq-sql-rule** skill), once rewritten as SQL against the real tables.
- **Classifications are suggestions,** made by the same name and domain patterns as for erwin models, with the same `high` / `medium` / `review` confidence. Nothing in a PDM states them. The patterns don't cover everything: a column like `pswd` (password) isn't flagged, so skim the columns too.

Then tell the user what's next: **wxdi-metadata-import** creates the tables in their database and imports them into wxdi; **erwin-wxdi-governance** loads the glossary.

## What the SQL holds, and the limits

| PowerDesigner | SQL |
|---|---|
| Table, column (Code), data type | Table and column (snake case; types mapped per dialect; unknown types become varchar(255)) |
| Mandatory column | `NOT NULL` |
| Primary key / other key or unique index | `PRIMARY KEY` / `UNIQUE` |
| Reference | `FOREIGN KEY`, when it joins to the parent's full primary or alternate key |
| Comment (or Description) | Table and column comments (Postgres `COMMENT ON`, SQL Server `MS_Description`) |
| View | `CREATE VIEW` from the model's own query, checked and lightly translated |

Not in the SQL, but in `metadata.json`: logical names, domains and their lists of values, business rules, extended attributes, owners. Not exported anywhere: non-unique indexes (listed as `IE` keys in `metadata.json` only), check constraints (low/high values), triggers, procedures, sequences, defaults.

## Files

- `scripts/export_model.py`: runs the parser for each output and assembles `metadata.json`.
- `scripts/pdm_diagram.py`: the viewer, using the erwin skill's viewer (`erwin_diagram.py`, `assets/template.html`).
- `scripts/pdm2sql.py`: the PDM reader, view checker and SQL writer (`pdm2sql.py --help` to run it alone); it reuses the erwin skill's SQL and glossary writers in `erwin2postgres.py`.
- `pdm2sql.py`, `erwin2postgres.py`, `erwinbin.py`, `erwin_diagram.py` and `template.html` are copies of the repository's `shared/` sources; fix them there and run `tools/sync.py`.
