# 0007: poe as the task runner

**Status:** Accepted

**Context:** dbt does not read `.env`, and CI and local runs should use one
command list, as in de-python-template.

**Decision:** `[tool.poe.tasks]` in `pyproject.toml`. `check` (`deps`, then
`lint`) is what CI runs. Warehouse tasks: `build`, `evaluate`,
`freshness`. `dbt` passes any command through. poe loads `.env` when it
exists. The `parse` task sets placeholder Snowflake values for unset
variables, since parsing renders the profile without connecting.

**Consequence:** Run dbt as `uv run poe dbt <command>`. A plain `dbt`
command sees only the shell's environment.
