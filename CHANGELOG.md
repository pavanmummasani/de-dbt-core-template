# Changelog

All notable changes to this template are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions
follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Generated projects receive these changes with `uvx copier update`.

## [Unreleased]

## [0.2.0] - 2026-11-30

### Security

- poe loads `.env` only for the `parse` task. In 0.1.0 every poe task did,
  so `poe lint` and `poe check` ran the pre-commit hooks, many of them
  third-party code, with Snowflake credentials in their environment. dbt
  1.12 and later reads `.env` itself when run from the project root.

### Removed

- The `poe dbt` passthrough task. Run `uv run dbt <command>` instead.

### Upgrade notes

- Replace `uv run poe dbt <command>` with `uv run dbt <command>` in scripts
  and docs.
- Custom poe tasks you added no longer get `.env` values. Run dbt directly,
  or give the task its own `envfile = { optional = ".env" }`.

## [0.1.0] - 2026-11-30

### Added

- Copier template for dbt Core 1.12 projects on Snowflake, with questions
  for project name, dbt project name, GitHub owner and Python version
  (3.12 or 3.13).
- dbt Labs structure guide layout (staging, intermediate, marts) with one
  documented, tested example source, staging model and fact table.
- `profiles.yml` with key-pair authentication; every value read from the
  environment. `.env.example` lists each setting.
- dbt packages dbt_utils and dbt-project-evaluator (1.x), pinned in
  `package-lock.yml`.
- uv environment with a committed lock file and `.python-version`.
- poe tasks `deps`, `parse`, `lint`, `check` (no warehouse needed) and
  `build`, `evaluate`, `freshness`, `dbt` (Snowflake).
- Pre-commit hooks: `dbt parse`, dbt-checkpoint, SQLFluff (jinja templater,
  Snowflake dialect), detect-secrets, pymarkdown, Vale, codespell, schema
  validation and zizmor.
- TruffleHog secret scan workflow, Dependabot for Actions, hooks and uv.
  Dependabot reads only root workflows, so template workflow pins are
  bumped by hand (see README troubleshooting).
- Template self-test workflow for each Python version. Runs on `main` are
  never cancelled by a newer push; only superseded pull request runs are.
- Decision records 0001 to 0009. Shared standards (prose lint, LF line
  endings, secret scanning) link to de-python-template's records (0008).

[Unreleased]: https://github.com/pavanmummasani/de-dbt-core-template/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/pavanmummasani/de-dbt-core-template/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/pavanmummasani/de-dbt-core-template/releases/tag/v0.1.0
