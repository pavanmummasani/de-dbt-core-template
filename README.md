# de-dbt-core-template

[![Template self-test](https://github.com/pavanmummasani/de-dbt-core-template/actions/workflows/template-ci.yml/badge.svg)](https://github.com/pavanmummasani/de-dbt-core-template/actions/workflows/template-ci.yml)

dbt Core project template (Copier) for Snowflake, with the dbt Labs project
structure, locked environments, key-pair authentication, secret scanning
and automated quality gates in pre-commit and GitHub Actions.

## Overview

This template generates the standard foundation for dbt Core projects on
Snowflake. It follows dbt Labs'
[How we structure our dbt projects](https://docs.getdbt.com/best-practices/how-we-structure/1-guide-overview)
guide and the folders from `dbt init`, with SQL style from
[dbt-labs/jaffle-shop](https://github.com/dbt-labs/jaffle-shop). Tooling
and repo practices match
[de-python-template](https://github.com/pavanmummasani/de-python-template).

- **Standard layout**: staging, intermediate and marts folders, with name
  prefixes and materializations from the structure guide
- **Reproducible environments**: uv installs dbt Core and dbt-snowflake
  from a committed `uv.lock`; dbt packages are pinned in `package-lock.yml`
- **No warehouse needed in CI**: `dbt parse`, dbt-checkpoint and SQLFluff
  run without a Snowflake connection or secrets
- **Secrets kept out of git**: `profiles.yml` reads every value from the
  environment, key-pair authentication only; detect-secrets, TruffleHog
  and GitHub push protection catch leaks
- **One command, same as CI**: `uv run poe check`
- **Supply-chain hygiene**: generated projects get Dependabot for Actions,
  pre-commit hooks and uv; zizmor audits workflows; jobs run with
  least-privilege permissions; the secret scan fails if the TruffleHog
  action and scanner versions drift apart
- **Template updates**: generated projects pull new releases with
  `copier update`
- **Decision records**: every departure from the standard is documented in
  `docs/decisions/`

## Repository Structure

```text
de-dbt-core-template/
├── .github/
│   ├── workflows/
│   │   ├── secrets.yml               # TruffleHog secret scan of every push and pull request
│   │   └── template-ci.yml           # Self-test: generate sample per Python version, run all checks
│   └── zizmor.yml                    # Workflow security audit settings
├── docs/
│   └── decisions/                    # Decision records for the template design
├── template/                         # Everything below is rendered into a new project
│   ├── .github/
│   │   ├── workflows/ci.yml          # Project CI: uv sync --locked, then poe check
│   │   ├── workflows/secrets.yml     # TruffleHog secret scan
│   │   ├── dependabot.yml            # Actions, pre-commit hooks and uv updates
│   │   └── zizmor.yml
│   ├── docs/decisions/               # Project decision records (starts with 0000)
│   ├── models/
│   │   ├── staging/example/          # Example source and stg_ model
│   │   ├── intermediate/
│   │   └── marts/                    # Example fct_ model
│   ├── analyses/ macros/ seeds/ snapshots/ tests/
│   ├── .vale/styles/Slop/            # Prose rules: buzzwords, filler, em dashes
│   ├── .env.example                  # Every Snowflake setting, no real values
│   ├── .pre-commit-config.yaml       # Fast commit-time checks
│   ├── .secrets.baseline             # detect-secrets baseline
│   ├── sqlfluff_libs/                # SQLFluff stubs for dbt package macros
│   ├── .sqlfluff                     # SQL style rules, Snowflake dialect
│   ├── dbt_project.yml.jinja         # Structure guide folders and materializations
│   ├── package-lock.yml              # Exact dbt package versions
│   ├── packages.yml                  # dbt_utils, dbt-project-evaluator
│   ├── profiles.yml.jinja            # Snowflake key-pair profile from env vars
│   ├── pyproject.toml.jinja          # dbt dependencies, poe tasks
│   └── README.md.jinja               # Project README with its own Standards table
├── .gitattributes                    # LF line endings on every OS
├── .pre-commit-config.yaml           # Docs, prose, spelling and workflow checks for this repo
├── .vale.ini                         # Reuses the template's Vale rules
├── CHANGELOG.md                      # Changes per template version
├── copier.yml                        # Template questions and validation
├── LICENSE
└── README.md
```

Files ending in `.jinja` are rendered with the answers to the template
questions; all other files are copied as they are, so dbt's own
`{{ ref() }}` Jinja in models stays untouched.

## Getting Started

### For Data Engineers

**Prerequisites:** [uv](https://docs.astral.sh/uv/) and Git. uv installs
Python, dbt and every other tool. On Windows, run
`git config --global core.autocrlf input` once, so files keep LF line
endings.

1. Generate a new project:

   ```bash
   uvx copier copy gh:pavanmummasani/de-dbt-core-template my-dbt-project
   cd my-dbt-project
   ```

   Answer the four questions (see [Template Questions](#template-questions)).

2. Set up the environment (one time per clone):

   ```bash
   git init                      # skip if the folder is already a repo
   uv lock                       # first time only; commit uv.lock
   uv sync                       # creates .venv with dbt and dev tools
   uv run pre-commit install     # runs fast checks on every commit
   uv run poe deps               # installs dbt packages
   ```

3. Configure Snowflake access (key-pair authentication):

   ```bash
   cp .env.example .env
   # Fill in account, user, key path and passphrase, role, warehouse,
   # database and your dev schema. .env is git-ignored.
   uv run dbt debug              # checks the connection
   ```

4. Create a feature branch:

   ```bash
   git checkout -b feature/your-feature-name
   ```

5. Develop:
   - One staging model per source table in `models/staging/<source>/`,
     named `stg_<source>__<entity>`.
   - Business logic in `models/intermediate/` (`int_`) and
     `models/marts/` (`fct_`, `dim_`).
   - Describe every model and source in a `.yml` file next to it; test
     each primary key with `unique` and `not_null`.
   - Delete the `example` models once real ones exist.

6. Run every check locally:

   ```bash
   git add -A                    # pre-commit only checks files git tracks
   uv run poe check              # no warehouse needed
   uv run poe build              # dbt build on your dev schema
   uv run poe evaluate           # dbt-project-evaluator
   ```

7. Commit, push and open a pull request. Pre-commit runs on the commit; CI
   runs `poe check` on the PR.

8. **Merge**: once CI is green and the PR is approved, merge to `main`.

### For Template Maintainers

One-time setup after creating the repository on GitHub:

1. **Protect `main`** with a ruleset named `protect-main` (rulesets need a
   public repo on a free plan): block deletion and force pushes; require a
   pull request (0 approvals, squash merge only, conversations resolved);
   require these checks, with the branch up to date (names must match this
   repo's jobs exactly; a ruleset copied from another repo blocks every PR):
   - `Lint this repo (docs, prose, workflows)`
   - `Generate sample (Python 3.12) and run all checks`
   - `Generate sample (Python 3.13) and run all checks`
   - `Secret scan (TruffleHog)` Under **Settings → General**, turn on "Automatically delete head
   branches".
2. **Turn on security features** under **Settings → Code security**:
   Dependabot alerts and security updates, secret scanning, and push
   protection.
3. **Release a version** so projects can generate from it and update to it:

   ```bash
   git tag v0.1.0
   git push origin v0.1.0
   ```

   Use semantic versions, and move the `[Unreleased]` entries in
   `CHANGELOG.md` under the new version first.

## Configuration

### Template Questions

| Question           | Default                          | Validation                                  |
| ------------------ | -------------------------------- | ------------------------------------------- |
| `project_name`     | `my-dbt-project`                 | Lowercase letters, digits and hyphens       |
| `dbt_project_name` | `project_name` with `_` for `-`  | Lowercase letters, digits and underscores   |
| `github_owner`     | none (required)                  | Valid GitHub user or organization name; used in the CI badge |
| `python_version`   | `3.12`                           | `3.12` or `3.13`                            |

Answers are saved in the project's `.copier-answers.yml` and reused by
`copier update`.

### Snowflake Settings (`.env`)

`profiles.yml` reads every value with `env_var()`; the variables and what
each holds are listed in [`template/.env.example`](template/.env.example).
dbt (1.12 and later) reads `.env` from the folder it runs in, or a parent;
values already set in the shell win. Only dbt processes read `.env`: poe
loads it for the `parse` task only, so third-party pre-commit hooks never
see the credentials.

### GitHub Secrets

None are required. Generated CI needs no warehouse and uses only the
default `GITHUB_TOKEN`, with read-only access. A Snowflake build job, when
added, passes its secrets to steps through `env:`.

### Tool Configuration

| File                  | Controls                                                   |
| --------------------- | ---------------------------------------------------------- |
| `pyproject.toml`      | dbt and dev dependencies, poe tasks, pymarkdown settings   |
| `dbt_project.yml`     | Required dbt version, materializations per folder          |
| `packages.yml`        | dbt package version ranges (exact pins in `package-lock.yml`) |
| `.sqlfluff`           | SQL dialect, templater and style rules                     |
| `sqlfluff_libs/`      | SQLFluff stubs for dbt package macros (`dbt_utils`)        |
| `.pre-commit-config.yaml` | Hooks, including dbt-checkpoint name rules per folder  |

## Workflow Overview

```mermaid
graph LR
    A[Feature Branch] --> B[Commit]
    B --> C[pre-commit hooks]
    C --> D[Push + Pull Request]
    D --> E[CI: uv sync --locked<br/>poe check]
    E --> F{All checks green?}
    F -->|No| B
    F -->|Yes| G[Review + Merge to main]
    H[Dependabot PRs] --> D
    I[New template tag] -.copier update.-> D
```

### Workflow Triggers

| Event                                   | Workflow / tool                  | Description                                                  |
| --------------------------------------- | -------------------------------- | ------------------------------------------------------------ |
| `git commit`                            | pre-commit                       | dbt parse, dbt-checkpoint, SQLFluff, detect-secrets, docs, schemas, zizmor |
| Pull request opened or updated          | `ci.yml` (project)               | `uv sync --locked`, then `uv run poe check`                  |
| Push to `main`                          | `ci.yml` (project)               | Same as pull request                                         |
| Pull request or push to `main`          | `secrets.yml` (project and template) | TruffleHog scan of every commit; push scans are never cancelled |
| Manual dispatch                         | any workflow                     | On-demand run ("Run workflow")                               |
| Pull request or push to `main` (template) | `template-ci.yml`              | Lints this repo's docs and workflows; generates a sample per Python version and runs all checks |
| Weekly (project)                        | Dependabot                       | Grouped update PRs for Actions, hooks and uv (7-day cooldown) |

## Detailed Workflow Stages

### 1. Commit (pre-commit)

Fast checks with no warehouse connection block the commit on failure:
`dbt parse` writes the manifest, dbt-checkpoint checks it against the
structure guide, then SQLFluff, detect-secrets and the docs and workflow
hooks run. The full list, with comments, is in
[`template/.pre-commit-config.yaml`](template/.pre-commit-config.yaml);
[0006](docs/decisions/0006-pre-commit-scope.md) explains the scope.

### 2. Continuous Integration

`ci.yml` installs the exact locked environment and runs `uv run poe check`:
`dbt deps`, then every pre-commit hook on all files.

### 3. Warehouse Checks

Run against your Snowflake dev schema before opening a pull request:

| Task        | Runs                                                       |
| ----------- | ---------------------------------------------------------- |
| `build`     | `dbt build`: models, tests, seeds and snapshots            |
| `evaluate`  | dbt-project-evaluator: modeling, testing, documentation, structure and performance rules |
| `freshness` | `dbt source freshness`                                     |

### 4. Dependency Updates

In a generated project, Dependabot opens one grouped PR per ecosystem each
week, after a 7-day cooldown. dbt packages are not covered: bump
`packages.yml` by hand and run `uv run poe deps`. This template repo has no
Dependabot version updates ([0010](docs/decisions/0010-no-dependabot-in-template-repo.md)).

### 5. Template Updates

When a new template version is tagged, update a project from a clean
working tree:

```bash
uvx copier update --defaults
uv lock && uv run poe check
```

Copier applies a three-way merge and marks any conflicts inline for review.

## Standards

| Practice           | Standard                                          | Enforced by                                            |
| ------------------ | ------------------------------------------------- | ------------------------------------------------------ |
| Project layout     | dbt Labs structure guide                          | dbt-checkpoint name rules, dbt-project-evaluator       |
| Model docs, tests  | Every model documented, primary key tested        | dbt-checkpoint in pre-commit and CI                    |
| Sources            | Described, with freshness rules                   | dbt-checkpoint in pre-commit and CI                    |
| SQL style          | SQLFluff, Snowflake dialect, jaffle-shop rules    | pre-commit and CI                                      |
| No hard-coded tables | `ref()` and `source()` only                     | dbt-checkpoint in pre-commit and CI                    |
| Dependencies       | uv with a committed lock file; `package-lock.yml` | `uv sync --locked` in CI                               |
| Docs and prose     | Markdown structure, no buzzwords or filler        | pymarkdown and Vale in pre-commit and CI               |
| Secrets            | `.env` only, key-pair auth, never in code         | detect-secrets (commit), TruffleHog (CI), GitHub push protection |
| Workflow security  | Least-privilege permissions, zizmor audit         | pre-commit and CI                                      |
| Dependency updates | Projects: Dependabot, weekly, 7-day cooldown; this repo: by hand at release | GitHub; [0010](docs/decisions/0010-no-dependabot-in-template-repo.md) |
| Template integrity | Generate per Python version, run all checks       | [`template-ci.yml`](.github/workflows/template-ci.yml) |
| Decisions          | Nygard decision records                           | [`docs/decisions/`](docs/decisions)                    |

### Architecture Decisions

| No.  | Decision                                                                                          |
| ---- | ------------------------------------------------------------------------------------------------- |
| 0001 | [Base on the dbt Labs structure guide and `dbt init`](docs/decisions/0001-base-on-dbt-structure-guide.md) |
| 0002 | [Snowflake only, no warehouse in template CI](docs/decisions/0002-snowflake-only.md)              |
| 0003 | [dbt Core 1.x; dbt-project-evaluator 1.x](docs/decisions/0003-dbt-core-1-x.md)                     |
| 0004 | [SQLFluff with the jinja templater](docs/decisions/0004-sqlfluff-jinja-templater.md)              |
| 0005 | [uv-managed dbt; Python 3.12 by default](docs/decisions/0005-uv-and-python-3-12.md)               |
| 0006 | [Pre-commit runs fast checks only](docs/decisions/0006-pre-commit-scope.md)                       |
| 0007 | [poe as the task runner](docs/decisions/0007-poe-task-runner.md)                                  |
| 0008 | [Inherit standards from de-python-template](docs/decisions/0008-inherit-de-python-template-standards.md) (prose lint, LF, secret scanning) |
| 0009 | [Snowflake key-pair authentication](docs/decisions/0009-snowflake-key-pair-auth.md)               |
| 0010 | [No Dependabot version updates in the template repo](docs/decisions/0010-no-dependabot-in-template-repo.md) |

## Troubleshooting

### Common Issues

#### Pre-commit reports "(no files to check)"

- pre-commit only sees files git tracks. Run `git add -A` first.

#### `dbt parse` hook fails with "packages ... not installed"

- Run `uv run poe deps` once after cloning.

#### `uv sync --locked` fails in CI

- `uv.lock` is missing or out of date. Run `uv lock` and commit the result.

#### `Env var required but not provided` from dbt

- `.env` is missing a value, or dbt ran from a folder outside the project
  (for example with `--project-dir`), where it can't find `.env`.

#### `ModuleNotFoundError` inside `.venv` on Windows

- A path in `.venv` is longer than 260 characters. Move the project to a
  shorter folder, or turn on Windows long paths.

#### Commit blocked by dbt-checkpoint

- The hook names the model. Add it to a `.yml` file with a description and
  a test, or rename it to match its folder's prefix.

#### Commit blocked by SQLFluff

- Run `uv run sqlfluff fix <file>` and review the change.

#### Commit blocked by detect-secrets

- Move the value into `.env` and read it with `env_var()`.
- For a confirmed false positive, add `# pragma: allowlist secret` to the
  line.

#### Commit blocked by Vale or pymarkdown

- Vale names the word or phrase; rewrite the sentence in plain terms.

#### Secret scan fails

- A found key is live, or its live check errored: revoke the key at the
  provider, then remove it from history.
- "TruffleHog action is vX but version: is Y": the action tag was bumped
  without the scanner version (in a generated project, usually by
  Dependabot). Set the `version:` line in `secrets.yml` to the same number.

#### "mixed line ending" fails on Windows

- Files were written with CRLF. Set `git config --global core.autocrlf input`,
  commit, then run `git rm --cached -r -q . && git reset --hard` to rewrite
  them with LF.

### Debug Commands

```bash
uv run poe                       # list tasks
uv run dbt debug                 # test the Snowflake connection
uv run dbt ls -s staging         # list staging models
uv run pre-commit run sqlfluff-lint --all-files
uvx copier update --defaults --pretend
```

## Developing the Template

To test a change, generate a sample outside the repository and run every
check, the same way `template-ci.yml` does (Linux, macOS or Git Bash):

```bash
uvx copier copy --defaults --vcs-ref HEAD -d github_owner=example-org . /tmp/sample
cd /tmp/sample && git init -q && uv lock && uv sync --locked && git add -A
uv run poe check
```

Add `-d python_version=3.13` to test 3.13. Keep `--vcs-ref HEAD`: without
it, Copier renders the newest tag instead of your change. On Windows, use a
short destination such as `D:/de-dbt-sample` (see the long-path issue
above).

To test `copier update`, generate from a tag with the template's absolute
path as the source (a relative `.` is saved as `_src_path` and breaks the
update), commit the sample, change the template, then run
`uvx copier update --defaults --vcs-ref HEAD` in the sample.

This repo's own docs are checked by `uvx pre-commit run --all-files` at the
repository root.

## Additional Resources

- [Changelog](CHANGELOG.md)
- [Decision records](docs/decisions)
- [Generated project README](template/README.md.jinja)
- [How we structure our dbt projects](https://docs.getdbt.com/best-practices/how-we-structure/1-guide-overview)
- [dbt-checkpoint](https://github.com/dbt-checkpoint/dbt-checkpoint)
- [dbt-project-evaluator](https://dbt-labs.github.io/dbt-project-evaluator/)
- [SQLFluff](https://docs.sqlfluff.com/)
- [Copier](https://copier.readthedocs.io/)
- [uv](https://docs.astral.sh/uv/)

## Contributing

- Edit files under `template/` and prove the change with a generated sample
  (see [Developing the Template](#developing-the-template)).
- A change that departs from the dbt structure guide or a published
  standard ships with a decision record in `docs/decisions/`.
- Merges to `main` require a green `Template self-test` for every Python
  version.
- Every change adds a line under `[Unreleased]` in `CHANGELOG.md`.
- This repo has no Dependabot version updates (decision record 0010).
  Refresh action and hook pins by hand when a release needs it, in both
  `.github/` and `template/`.

## License

Released under the [MIT License](LICENSE).
