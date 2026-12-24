# ADR 0002 — Release governance

- **Status:** Accepted
- **Date:** 2026-12-24
- **Lab:** Lab 12

## Context

Audit time. We need to answer, from the public API rather than from memory or
spreadsheets: who changed `src/domain/`, who reviewed it, which gates were
bypassed, and what reached production. This ADR records the audit answers and
the release-governance model they describe for the `comb-rain/xghcollab`
repository.

## Audit trail reconstruction

The audit is produced by `curriculum/scripts/audit-trail.sh`:

```bash
bash curriculum/scripts/audit-trail.sh --since 90d
bash curriculum/scripts/audit-trail.sh --path src/domain/
bash curriculum/scripts/audit-trail.sh --format json
```

### Pull requests touching `src/domain/` in the last 90 days

| PR  | Title                                 | Approved by  |
| --- | ------------------------------------- | ------------ |
| #13 | [Lab 04] Fix the tax rounding         | `july-kuang` |
| #14 | [Lab 06] CI as the gate               | `july-kuang` |
| #17 | [Lab 07] Cover GB tax calculation     | `july-kuang` |
| #19 | [Lab 09] Round the tax rate correctly | `july-kuang` |

Every merge touching `src/domain/` carries an approval from a second actor
(`july-kuang`), a member of `team-core`, which owns `/src/domain/` in
`.github/CODEOWNERS`.

### Merges that bypassed a rule

The audit script infers a bypass candidate from a merged pull request that
carries **zero approving reviews** — on the Free plan there is no bypass-event
endpoint, so the missing approval is the durable signal an `--admin` merge
leaves behind. The current candidates are:

- **#5 — [Lab 01] Export order report as CSV** (0 approving reviews, merged
  before the `main-protection` ruleset existed).
- **#1 — [Lab 00] least-privilege drill** (0 approving reviews, the merged
  drill PR from Lab 00, also before the ruleset existed).

The `main-protection` ruleset's bypass list names one actor: the team
`team-core` (`actor_type: Team`, `bypass_mode: pull_request`). The team,
not a person, is the unit of emergency access, and the record shows which
actor was permitted to bypass the `pull_request` rule. The hotfix PR #19 was
merged from `hotfix/42-tax-rounding` through the governed path with an
approval from `july-kuang`.

### Commits, deployments and environment approvals

- `main` receives commits only through pull requests; the latest commits are
  conventional commits (`feat: harden the supply chain`,
  `fix: bump minimist from 1.2.5 to 1.2.6`, `docs: add hotfix and rollback
runbooks`).
- **staging** deploys automatically on pushes to `main`.
- **production** deployments are recorded for every push to `main` (for
  example `04df727`, `c1083f9`, `6e10f21`, `51e92ae`, `f5eb861`). Production
  is gated by the `production` environment's required reviewer
  (`july-kuang`) and branch policy (`main`). Deployment `8785972761`
  (`04df727`) succeeded after the reviewer approved it; later deployments
  remain in `waiting` until an approval lands.
- Releases published: `v0.1.0` (from `main`) and `v0.1.1` (cut from the
  hotfix branch `hotfix/42-tax-rounding` before merge).

## Governance model

- **Branch rules:** two active rulesets — `main-protection` (default branch:
  deletion/non-fast-forward protection, pull request with 1 approval and
  last-push approval, required status checks `verify (24)`, `verify (25)`,
  `pr-title`, conventional commit message pattern) and `hotfix-track`
  (`hotfix/**`, non-fast-forward only). Classic branch protection on `main`
  requires a code-owner review and restricts pushes to `team-platform`.
- **Ownership:** `.github/CODEOWNERS` maps `*` and `/docs/runbooks/` to
  `team-platform`, `/src/domain/` to `team-core`, `/curriculum/` to
  `team-web`. The `codeowner-approval` CI job additionally requires an
  approving review from an owner who is **not** the pull request author.
- **Who can bypass:** only the `team-core` team in the `main-protection`
  ruleset's bypass list (`bypass_mode: pull_request`), plus organization
  owners where the platform allows an admin bypass. Bypasses are recorded in
  the audit trail.
- **Staging and production:** the `staging` environment accepts deployments
  from protected branches automatically; the `production` environment
  requires a reviewer and a custom branch policy limited to `main`.
- **Emergency path:** create `hotfix/<issue>-<slug>` from `main`, fix
  minimally, open a PR, cut the release from the hotfix branch before
  merging, get a second-actor approval, and merge as a bypass actor (or
  ship from the hotfix branch and reconcile later). Afterward, open a
  `main` → sprint-branch pull request to reconcile.

## Decision

We adopt this governance model and the API-based audit trail as the
repository's release-governance record. The audit script is extended to
support path filtering (`--path`), per-section JSON output
(`--format json`) and the `--since` window, so audit questions are answered
by queries rather than manually.

## Consequences

- Every change to `src/domain/` is attributable to a pull request with a
  second-actor approval, and production only ships after a recorded human
  review.
- The bypass list is deliberately small (a team) and auditable; adding a
  bypass actor is a visible, reviewable change to policy-as-code.
- The Free plan limits the audit to inference (no bypass-events endpoint and
  no organization audit log); a bypass is inferred from a merged PR with no
  approving review. On GitHub Enterprise the same questions are answered by
  the audit log and bypass events directly.

## Alternatives considered

- **Personal bypass lists:** rejected — GitHub does not accept a user as a
  ruleset bypass actor, and a personal bypass would be harder to audit than
  a team.
- **Relying on reviewers' memory instead of rulesets:** rejected — a
  convention that is not enforced by the platform fails under deadline
  pressure.
- **Letting anyone merge hotfixes:** rejected — a looser `hotfix/**`
  ruleset cannot relax `main`; rulesets aggregate and the most restrictive
  wins.

<!-- produced-by: Lab 12 — governance-drill -->
