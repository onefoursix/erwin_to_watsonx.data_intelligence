# erwin → watsonx.data intelligence

## Overview

This project provides an example of how to import an [erwin Data Modeler](https://www.quest.com/products/erwin-data-modeler) model into IBM watsonx.data intelligence using a set of custom skills you can add to IBM Bob, Claude, or your AI of choice. For this example, I'll use IBM Bob.

Your prompts can be simple instructions like: *"open the eMovies model"*, *"import the emovies schema into wxdi with lineage"*, *"do the governance import for eMovies"*. Each skill checks first, explains what it will change, and asks before anything that needs your decision (running DDL, which account, publishing terms, which classifications).

You can download a trial copy of erwin Data Modeler from Quest's web site, though that only runs on Windows and I could not get it to  work.  However, that download includes a sample model named `eMovies.erwin` that we'll use for this example. I have included a copy of that model in the project [here](erwin/).

## Prerequisites

- A watsonx.data intelligence environment.  For this example I am using this TechZone instance;

<img src="images/techzone.png" alt="techzone" width="300" style="margin-left: 60px;"/>

- If lineage isn't working in your .data intelligence SaaS environment (not related to this example), use the workaround [here](https://ibm-cloud.slack.com/archives/C039TGS2LG7/p1795770995889619?thread_ts=1795573771.654069&cid=C039TGS2LG7). Hopeully that issue will be resolved soon.

- An IBM Cloud API key 

- The .data intelligence MCP server (optional, as the skills use the API, but always useful to get projects, show lineage, etc...)

- [Optional] An RDBMS is needed if you want to import lineage from the erwin model.  In a production deployment, chances are the model has already been deployed to an RDBMS and you could simply import lineage from that. If not, you can use the technique described below to import lineage using an RDBMS such as Postgres, DB2, SQLServer, Oracle, etc... This is needed for now as the current version of .data intelligence does not yet have an erwin scanner. This example will populate a scratch database (in this case Postgres) with tables and views created from the model, run a lineage import, and then you are free to drop the scratch database.  This approach is obviously brute force and won't be necessary once .data intelligence includes an erwin scanner.  The database needs to be network reachable from .data intelligence SaaS.  You could use DB2 from watsonx.data or an instance of Postgres hosted by [aiven](https://aiven.io/free-postgresql-database), using their free plan. Other providers of online free PostgreSQL are [Neon](https://neon.com/docs/postgres/overview) and [Supabase](https://supabase.com).

- IBM Bob with the skills from this project installed

- A Python 3.8+ environment and `curl` to run the skill's scripts

- Create a file named `.env` at the root of this project based on the file `.env.example` and set your IBM Cloud API key, .data intelligence URL, and database info.

- See the **Setup Steps** at the end of this README for detailed setup instructions



## Skill #1 - erwin-model-export

The skill [`erwin-model-export`](skills/erwin-model-export/SKILL.md) asks for a model, reads the `.erwin` file, and creates the following artifacts:

- An interactive **model viewer** page for the erwin model 
- A JSON file that contains all of the model's metadata 
- A SQL script that can be used to create all of the model's tables, keys, descriptions and views.

The model viewer page is particularly useful because we can fully explore the erwin model without needing to run the erwin application.  Here is an IBM Bob session that uses this skill:

An example IBM Bob prompt is:
```
Use the erwin-model-export skill on the model eMovies.erwin, generate postgres compatible SQL, and then open the model viewer
```

Here is IBM Bob's response:

<img src="images/bob1.png" alt="bob1" width="900" style="margin-left: 60px;"/>


Here is the top level of the interactive model viewer IBM Bob generated:

<img src="images/model-1.png" alt="model viewer" width="1300"/>

You can open a copy of the generated interactive viewer by cloning this project to your local machine and opening the file `work-example/emovies/eMovies.diagram.html` in your browser.

Note that the model includes:

- 9 tables
- 75 columns
- 13 relationships
- 2 views
- 4 subject areas
- 66 business terms
- 40 classification suggestions
- 17 domains

Click on any object to see its description, business terms, keys, and classifications:

<img src="images/model-2.png" alt="model viewer" width="1300"/>
 
The model's metadata is in the file [emovies.metadata.json](work-example/emovies/emovies.metadata.json)

The generated SQL for the model is in the file 
[emovies.postgres.sql](work-example/emovies/emovies.postgres.sql)




## Skill #2 - wxdi-metadata-import

The skill [`erwin-model-export`](skills/erwin-model-export/SKILL.md) optionally creates the scratch database schema, tables, and views from the model,  creates a read-only login in the database, then runs a wxdi **metadata import, with or without lineage**, through a platform connection.

An example IBM Bob prompt is:
```
Create and run a metadata import with lineage in the project eMovies using the wxdi-metadata-import skill on the tables and views created in the previous step 
```

Here is IBM Bob's response:

<img src="images/bob2.png" alt="bob2" width="900" style="margin-left: 60px;"/>

Here is a screenshot of the captured lineage between the database views and tables:

<img src="images/lineage1.png" alt="lineage1" width="900" style="margin-left: 60px;"/>

And here are the project assets created, including the metadata import job and the data assets:

<img src="images/project1.png" alt="project1" width="900" style="margin-left: 60px;"/>


## Skill #3 - erwin-wxdi-governance

The skill [`erwin-wxdi-governance`](skills/erwin-wxdi-governance/SKILL.md) creates a top-level **category** named after the model and nested categories for its subject areas, imports the **business terms**, **publishes** them (completing the Publish task, with the user's OK), publishes the tables, columns and views to the **catalog**, **assigns the terms**, and assigns **classifications** such as PII to the columns 

An example IBM Bob prompt is:
```
Do the governance import for eMovies using the catalog eMovies
```

Here is IBM Bob's response:

<img src="images/bob3.png" alt="bob3" width="900" style="margin-left: 60px;"/>
 
I approve the tasks:

<img src="images/bob4.png" alt="bob4" width="900" style="margin-left: 60px;"/>

<img src="images/bob5.png" alt="bob5" width="900" style="margin-left: 60px;"/>


The following category and subcategories were created during the import:

<img src="images/categories.png" alt="categories" width="900" style="margin-left: 60px;"/>

Multiple business terms and descriptions were published with the new subcategories:

<img src="images/bus_terms.png" alt="bus_terms" width="900" style="margin-left: 60px;"/>

Assets were published to the eMovies Catalog:

<img src="images/catalog1.png" alt="catalog1" width="900" style="margin-left: 60px;"/>

Columns have business terms, descriptions, and classifications:

<img src="images/catalog2.png" alt="catalog2" width="900" style="margin-left: 60px;"/>

The lineage view is now enriched with keys, descriptions, business terms, and classifications: 

<img src="images/lineage2.png" alt="lineage2" width="900" style="margin-left: 60px;"/>

## Artifacts generated by the skills

```
.erwin ──(1)──► work/<schema>/<schema>.metadata.json ───────────────(3)──► glossary, catalog, terms, classifications
                work/<schema>/<schema>.<dialect>.sql ──(2)──► database ──► wxdi project assets ─┘
                work/<schema>/<Name>.diagram.html  (viewer, published as an Artifact)
```

`work/` and `.env` live in the project home: this repository's root, found by walking up from each skill (`ERWIN_WXDI_HOME` overrides it). Git ignores both.

## Setup Steps

Clone this project's repository, then link its skills folders into Bob's global skills folder.

Bob loads any folder containing a `SKILL.md` from `~/.bob/skills/` (global) or `<project>/.bob/skills/` (one project). If both hold a skill with the same name, the project one wins.

**1. Get the repository.** It holds the three skills plus the shared scripts they depend on.
```bash
git clone https://github.com/onefoursix/erwin_to_watsonx.data_intelligence.git
cd erwin_to_watsonx.data_intelligence
```

**2. Link the skills into Bob.** Use symlinks, not copies.
```bash
mkdir -p ~/.bob/skills
for s in erwin-model-export wxdi-metadata-import erwin-wxdi-governance; do
  ln -s "$PWD/skills/$s" ~/.bob/skills/$s
done
```
The scripts find `.env` and `work/` by walking up from their own real path. With a symlink that path leads back into the repository, so they work from any workspace. If you copy the folders instead, they won't find `.env`. In that case set `ERWIN_WXDI_HOME` to the repository path, or open the repository itself as the Bob workspace.

To install for one project only, use `<project>/.bob/skills/` instead of `~/.bob/skills/`.

**3. Set up the environment.**
```bash
cp .env.example .env     # fill in the values below
python3 -m venv venv && venv/bin/pip install psycopg2-binary pymssql
```
- **wxdi:** set `ibm_cloud_api_key` and `di_service_url` in `.env`.
- **Database:** set the `postgres_*` or `sqlserver_*` keys for the scratch database. It must be reachable from watsonx.data intelligence SaaS.
- **Tools:** you need Python 3.8+ and `curl`. The venv with the database drivers is only needed for skill 2.

**4. Put the model where skill 1 looks.** The skill's lookup table points at `~/Documents/My Models/eMovies.erwin`. The repository includes a copy in `erwin/`. Either copy it there or give Bob the path.

**5. Restart Bob and check.** Type `/skills` or `$` in Bob, and the three skills should appear. Then run the same prompts as before: export, then metadata import, then governance.

The skills call the watsonx.data intelligence REST API directly using the `.env` key. They don't need the MCP server. 

## Tests

On eMovies (EMOVIES 15.2: 9 tables, 75 columns, 13 foreign keys, 2 views), AWS RDS Postgres , wxdi SaaS (ca-tor), November 2026:

- **Skill 1:** both SQL scripts, the viewer, and `metadata.json` (5 categories, 66 terms, 123 term assignments, 30 classification suggestions).
- **Skill 2:** deployed into Postgres and created a read-only login (proved read-only); the metadata import gave 11 assets with every primary key, all 13 foreign keys and every description.
- **Skill 3:** 66 terms published, 11 assets in the catalog, 123 term assignments and 48 column classifications.
