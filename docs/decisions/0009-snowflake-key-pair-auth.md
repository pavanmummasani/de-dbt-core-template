# 0009: Snowflake key-pair authentication

**Status:** Accepted

**Context:** Snowflake is retiring password-only sign-in for users, and
passwords in `.env` are easy to leak.

**Decision:** `profiles.yml` uses `authenticator: snowflake_jwt` with an
encrypted private key whose path and passphrase come from the environment.
Every profile value is an `env_var()`, so the file holds no credentials and
is committed. `dev` and `prod` share one shape; each runner sets its own
role, database and schema.

**Consequence:** Each user or service creates a key pair once. Least
privilege is set by the role in each environment, not by the template.
