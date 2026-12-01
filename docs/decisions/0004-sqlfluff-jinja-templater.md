# 0004: SQLFluff with the jinja templater

**Status:** Accepted

**Context:** The brief named `sqlfluff-templater-dbt`. That templater
compiles the project, and with the Snowflake adapter it opens a
connection, so it fails with no warehouse (tested with dbt-core 1.12.7 and
SQLFluff 4.5.0).

**Decision:** Use the SQLFluff `jinja` templater with `apply_dbt_builtins`
(stubs for `ref`, `source`, `var`, `is_incremental`) and the project's
`macros/` folder. Turn off rule `AM04`, which flags the dbt style guide's
`select * from <cte>` import pattern.

**Consequence:** Linting needs no credentials and runs in CI. Package
macros are not loaded, so `sqlfluff_libs/dbt_utils.py` (the templater's
`library_path`) renders any `dbt_utils.<macro>(...)` call as a placeholder
name. Each new package whose macros models call needs a module like it.
