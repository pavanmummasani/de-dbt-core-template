# 0007: poe as the task runner

**Status:** Accepted (changed in 0.2.0: poe loads `.env` for `parse` only)

**Context:** CI and local runs should use one command list, as in
de-python-template. dbt Core 1.12 and later reads `.env` from the folder it
runs in (or a parent), with shell values taking precedence.

**Decision:** `[tool.poe.tasks]` in `pyproject.toml`. `check` (`deps`, then
`lint`) is what CI runs. Warehouse shortcuts: `build`, `evaluate`,
`freshness`; any other dbt command runs as `uv run dbt <command>`. poe loads
`.env` only for `parse`, which sets placeholder Snowflake values for unset
variables, since parsing renders the profile without connecting. That
reaches only the dbt process, so third-party pre-commit hooks run by `lint`
never get Snowflake credentials.

**Consequence:** Only dbt processes read the credentials. 0.1.0 loaded
`.env` into every poe task, including `lint`.
