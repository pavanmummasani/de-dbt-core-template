# 0006: Pre-commit runs fast checks only

**Status:** Accepted

**Context:** Slow commit hooks get skipped. `dbt build` needs a warehouse
and minutes; `dbt parse` needs neither.

**Decision:** Hooks: file hygiene, `dbt parse` (local hook from the locked
environment, writes the manifest), dbt-checkpoint manifest hooks (model
docs, tests and properties files, source descriptions and freshness, no
hard-coded tables, no trailing semicolons, name prefixes per folder),
SQLFluff, detect-secrets, pymarkdown, Vale, codespell, schema checks and
zizmor. No Ruff or mypy: the project has no Python code.

**Consequence:** dbt-checkpoint hooks that need `catalog.json` (warehouse
column checks) are not used.
