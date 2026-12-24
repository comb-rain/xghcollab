# Governance summary

How change is controlled in this repository, and who can override it.

## How a change reaches `main`

1. **Issue → branch → pull request.** Work is tracked in an issue, developed
   on a purpose-named branch (`feat/…`, `fix/…`, `docs/…`, `chore/…`,
   `hotfix/…`, `lab/…`, or a `dependabot/…` branch), and proposed as a pull
   request titled `[Lab NN] …`.
2. **Review gate.** `main` is protected by rulesets and classic branch
   protection:
   - `main-protection` ruleset: pull request required, 1 approving review,
     last-push approval, review-thread resolution, required status checks
     (`verify (24)`, `verify (25)`, `pr-title`), conventional commit message
     pattern, deletion and non-fast-forward protection.
   - `hotfix-track` ruleset: `hotfix/**` branches, non-fast-forward only.
     It never relaxes `main` — rulesets aggregate and the most restrictive
     wins.
   - Classic branch protection: "Require review from Code Owners" and pushes
     restricted to `team-platform`.
   - `codeowner-approval` CI job: an approving review must come from an owner
     of the changed paths (`.github/CODEOWNERS`) who is **not** the author.
3. **CI gate.** `verify (24)` and `verify (25)` run format, lint (including
   unused-disable-directive detection), typecheck, tests, coverage, audit,
   gitleaks, osv-scanner and Semgrep; `pr-title` enforces the PR title format.
4. **Release gate.** Merging to `main` triggers the Release workflow: build,
   artifact upload, automatic **staging** deployment, then **production**,
   which pauses for the `production` environment's required reviewer and
   accepts deployments only from `main`. Releases are published as GitHub
   Releases.

## Ownership map (`.github/CODEOWNERS`, last match wins)

| Path              | Owner           |
| ----------------- | --------------- |
| `*`               | `team-platform` |
| `/src/domain/`    | `team-core`     |
| `/docs/runbooks/` | `team-platform` |
| `/curriculum/`    | `team-web`      |

## Who can override, and how it is recorded

- **Ruleset bypass:** the `main-protection` ruleset names the team
  `team-core` as a bypass actor (`bypass_mode: pull_request`). A bypass is
  permitted for merging a pull request, recorded in the audit trail, and
  intended for an emergency — not routine work.
- **Organization owners** can administer the organization and its
  configuration; changes to rulesets, branch protection, environments and
  CODEOWNERS are themselves visible, reviewable changes.
- **Production approvals:** the `production` environment names
  `july-kuang` as required reviewer; each deployment approval is part of the
  deployment history.
- **Reject, don't approve-by-accident:** a pending production deployment can
  be rejected. The rejection is a normal action and keeps `main` clean.

## Emergency path

Create `hotfix/<issue>-<slug>` from `main`, make the smallest fix, open a PR,
cut the release from the hotfix branch **before** merging, get a second-actor
approval, and merge as the bypass actor (or ship from the hotfix branch and
reconcile later). Afterward, reconcile `main` back to the sprint branch with
a `main` → sprint-branch pull request. See `hotfix.md` and `rollback.md`.

## Auditing governance

`curriculum/scripts/audit-trail.sh` answers from the API: which pull requests
touched a path and who approved them, which merges had no approving review
(bypass candidates), which commits reached `main`, and which deployments and
workflow runs happened. `curriculum/scripts/check-docs.sh` verifies that
every document under `docs/` declares the lab that produced it.

## Enterprise reality

On GitHub Enterprise these controls gain: organization audit log, SAML SSO,
Enterprise Managed Users (automatic offboarding via the identity provider),
org-wide rulesets that repositories cannot opt out of, required workflows,
merge queue, and the full GitHub Advanced Security suite.

<!-- produced-by: Lab 12 — governance-drill -->
