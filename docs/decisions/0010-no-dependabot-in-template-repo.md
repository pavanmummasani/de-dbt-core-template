# 0010: No Dependabot version updates in the template repo

**Status:** Accepted (since 0.2.1)

**Context:** Dependabot cannot see workflows under
`template/.github/workflows/`, so every Actions bump updated this repo's CI
only and left the template behind. Keeping the two in sync by hand each
week was work with little payoff: every generated project ships its own
`dependabot.yml` and catches up in its first week. de-python-template made
the same choice in its 0.2.5 (its record 0010).

**Decision:** No `.github/dependabot.yml` in this repo. GitHub Dependabot
alerts and security updates stay on, so known vulnerabilities still raise
alerts and pull requests. Pins in this repo and in `template/` are refreshed
by hand when a release needs it.

**Consequence:** New projects can start with older pins and get Dependabot
pull requests soon after generation. This repo's CI may need a manual bump
when GitHub retires an old action runtime.
