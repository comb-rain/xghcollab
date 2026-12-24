# Security incident runbook

What to do when a credential leaks, or when a scanner flags a secret.

## The order matters: rotate first, then remove

Assume a leaked credential has already been harvested. Deleting the commit or
file does not un-leak it, and history on a public repository is already
copied. So:

1. **Rotate the credential** — revoke the leaked key/token and issue a
   replacement in the system that owns it. Do this before anything else.
2. **Remove** the secret from the current code: replace the literal with a
   value read from the environment (and add an example name, not a value, to
   `.env.example`).
3. **Purge history if needed** — rewrite the branch/commit only if it has not
   been shared; on a public repository assume it has been shared and treat
   rotation as the real fix. Use push protection and secret scanning to catch
   repeats.
4. **Verify** that the old credential is dead and the new one is stored as a
   secret (environment secret, not in code).

## If push protection blocks a push

GitHub's secret scanning push protection rejects the push before anything
reaches the server — the commit stays local. Fix it locally, amend the commit
(the branch was never pushed, so nothing on the server is rewritten), then
push again. Do not try to bypass push protection.

## Scanner workflow

- **gitleaks** scans the working tree for secret-shaped values.
- **CodeQL** runs on pushes, pull requests and weekly for code weaknesses.
- **osv-scanner** checks dependencies against the OSV database.
- **Semgrep** runs custom rules in `.semgrep/`, including
  `no-console-in-application` — a disable comment that silences ESLint is not
  honoured by independent scanners.

## If a vulnerability is reported

1. Identify the affected dependency or code path and the advisory.
2. Rotate any exposed credential involved.
3. Apply the fix (upgrade or patch), add or update a regression test, and
   open a regular pull request through the review gate.
4. If an emergency bypass was used, record who authorised it and why; every
   bypass is in the audit trail.

## Announce and record

Record what leaked, when it was rotated, what was removed, who approved any
bypass, and what prevented recurrence. Never delete the audit trail.

<!-- produced-by: Lab 11 — supply-chain-security -->
