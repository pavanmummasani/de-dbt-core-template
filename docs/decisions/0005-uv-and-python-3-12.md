# 0005: uv-managed dbt; Python 3.12 by default

**Status:** Accepted

**Context:** dbt Core and its adapter are Python packages. Every machine and
CI must install identical versions, the same way as de-python-template.

**Decision:** uv with `.python-version` and a committed `uv.lock`; CI runs
`uv sync --locked`. No `[build-system]`: the project is not a Python
package, so uv manages the environment only.
Python 3.12 by default (3.13 offered). SQLFluff, poe and pre-commit are
locked dev dependencies. dbt packages are pinned in `package-lock.yml`.

**Consequence:** In generated projects, Dependabot updates `uv.lock`, hook
revs and Actions (this repo bumps by hand, record 0010). It
does not cover dbt packages, which are bumped by hand.
