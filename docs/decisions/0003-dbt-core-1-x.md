# 0003: dbt Core 1.x; dbt-project-evaluator 1.x

**Status:** Accepted

**Context:** dbt 2.0 is a release candidate on PyPI. dbt-project-evaluator
2.x and jaffle-shop `main` need it. The stable line is dbt Core 1.12.

**Decision:** Depend on `dbt-core>=1.12,<2` and `dbt-snowflake>=1.12,<2`,
require the same range in `dbt_project.yml`, and pin
dbt-project-evaluator to `>=1.0.0,<2.0.0` as its README advises for dbt 1.x.

**Consequence:** Moving to dbt 2 is a separate template release: raise the
ranges, move the evaluator to 2.x (checks instead of models), and record
the change here.
