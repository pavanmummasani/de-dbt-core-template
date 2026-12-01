# 0002: Snowflake only, no warehouse in template CI

**Status:** Accepted

**Context:** The portfolio brief asked for an adapter question with DuckDB
as the CI default. Projects built from this template run on Snowflake;
Databricks has its own template. A Snowflake trial lasts 30 days, so
template CI cannot depend on it.

**Decision:** Support Snowflake only, with no adapter question and no
DuckDB. Template and project CI run every check that needs no connection:
`dbt deps`, `dbt parse`, dbt-checkpoint on the manifest, SQLFluff, and the
docs and secret hooks.

**Consequence:** CI does not prove that models build. `dbt build`,
dbt-project-evaluator and source freshness run against Snowflake
(`poe build`, `poe evaluate`, `poe freshness`), locally first and later in
a project CI job with Snowflake secrets.
