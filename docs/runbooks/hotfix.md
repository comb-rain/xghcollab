# Hotfix runbook

What to do when production is failing and `main` cannot accept a normal
release. It is 23:40: restore service quickly **without pretending the
emergency did not happen** and without tearing down governance for everyone
else.

## Rules first: the hotfix ruleset does not relax `main`

A ruleset targeting `hotfix/**` governs pushes to hotfix branches and pull
requests **into** hotfix branches. It does not relax the rules on `main`.
Rulesets have no priority: every applicable ruleset aggregates and the most
restrictive rule wins. A pull request from `hotfix/…` into `main` is still
governed by the `main` ruleset (approval, required status checks, branch
policy).

## Who may authorise a bypass

Only the actors named in the `main` ruleset's bypass list — a **team** (not a
person) — may bypass a rule. In this repository that team is `team-core`,
with `bypass_mode: pull_request`. An organization owner can add or remove a
bypass actor; nobody grants themselves a personal bypass.

## How the authorisation is recorded

Every bypass is recorded in the repository's audit trail (and the bypass is
attributable to the actor whose token merged or pushed). The record is the
difference between "we shipped fast" and "we shipped fast, and anyone can
prove exactly who authorised it". Do not delete or rewrite that history.

## The hotfix path

1. **Create the branch from `main`**:
   `hotfix/<issue>-<slug>`, e.g. `hotfix/42-tax-rounding`, and make the
   smallest fix that restores service.
2. **Open the pull request** against `main`, titled `[Lab 09] …` (the
   `pr-title` check requires that format).
3. **Cut the release before merging.** Tag a release from the hotfix branch
   while the branch still exists:
   ```bash
   gh release create v0.1.1 --target hotfix/42-tax-rounding --generate-notes \
     --title "v0.1.1" --repo comb-rain/xghcollab
   ```
   If the branch is deleted on merge first, there is nothing left to tag.
4. **Get a second actor.** The author cannot approve their own pull request;
   a `team-core` member (e.g. `july-kuang`) reviews and approves.
5. **Merge using the bypass**, as the bypass actor:
   ```bash
   GH_TOKEN="$(gh auth token --user "$TEAM_CORE_MEMBER")" \
     gh pr merge <n> --repo comb-rain/xghcollab --merge --admin
   ```
   `--admin` only tells the CLI not to refuse locally; the server decides and
   allows it because the token belongs to a bypass actor.

Alternatively, **do not merge to `main` at all**: ship the fix from the
hotfix branch, cut the release there, and let `main` catch up later.

## Reconciliation step

After the emergency, reconcile the sprint branch with `main`: open a pull
request from `main` → the sprint branch (or cherry-pick later). That pull
request is a **synchronisation, not a change** — its head is the default
branch, so the branch-name convention does not apply to it. Do not
cherry-pick the fix during an active sprint branch: it creates duplicate
commits and conflicts; the ordering rule is **fix first, reconcile after the
sprint branch's own work is merged**.

## Merge queue note

A merge queue re-tests each pull request against the current `main` before
merging it, which solves "`main` moved underneath my PR" for **routine**
merges. It is not a hotfix mechanism: it does not give you a way to ship at
23:40 something `main` cannot accept yet.

<!-- produced-by: Lab 09 — hotfix-path -->
