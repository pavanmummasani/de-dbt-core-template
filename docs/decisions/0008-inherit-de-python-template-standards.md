# 0008: Inherit standards from de-python-template

**Status:** Accepted

**Context:** `de-python-template` holds the shared standards for this
portfolio. Its records explain each choice. Copies here would drift from
the originals.

**Decision:** Adopt these de-python-template v0.2.3 records unchanged:

- [0007: Lint Markdown structure and prose](https://github.com/pavanmummasani/de-python-template/blob/v0.2.3/docs/decisions/0007-markdown-and-prose-linting.md)
- [0008: Force LF line endings](https://github.com/pavanmummasani/de-python-template/blob/v0.2.3/docs/decisions/0008-force-lf-line-endings.md)
- [0009: Layered secret scanning](https://github.com/pavanmummasani/de-python-template/blob/v0.2.3/docs/decisions/0009-layered-secret-scanning.md)

Only additions are recorded here: `dbt deps` also writes CRLF on Windows,
which `.gitattributes` fixes; `.gitignore` blocks `*.p8` and `*.pem`
Snowflake private keys. Pre-commit scope and the poe tasks differ for dbt,
so they keep their own records (0006, 0007).

**Consequence:** A change to a shared standard is made in de-python-template
first, then adopted here by updating the links.
