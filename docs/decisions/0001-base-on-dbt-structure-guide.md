# 0001: Base on the dbt Labs structure guide and `dbt init`

**Status:** Accepted

**Context:** dbt Labs publishes "How we structure our dbt projects"
(staging, intermediate, marts) and `dbt init` creates the standard folders.
dbt-labs/jaffle-shop is their reference project, but its `main` branch now
needs dbt 2 and dbt Cloud.

**Decision:** Start from the `dbt init` folders and `dbt_project.yml`, add
the structure guide's layout, naming (`stg_`, `int_`, `fct_`, `dim_`) and
materializations (views, ephemeral, tables). Take SQL style and the
SQLFluff rule settings from jaffle-shop. Replace the `dbt init` example
models with one documented, tested source to mart chain.

**Consequence:** dbt-checkpoint and dbt-project-evaluator enforce the same
conventions. The example models are deleted once real models exist.
