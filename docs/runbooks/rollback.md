# Rollback runbook

How to undo a bad release safely, and what to record afterwards.

## 1. Stop the bleeding

- If a production deployment is still **waiting for approval**, reject it
  rather than approving and reverting it later.
- If a release was started by mistake, cancel the Release workflow run; do
  not edit the deployment history — it is the audit record.

## 2. Restore the last known-good state

- Re-deploy the previous good release (or the last successful production
  deployment) using the Release workflow from its `main` commit.
- If the bad change is already merged and `main` is mid-sprint, use the
  **hotfix path** (see `hotfix.md`): branch `hotfix/…` from `main`, restore
  the good behaviour in a small commit, cut the release from the hotfix
  branch, and merge through the governed path. Do not force-push or rewrite
  `main`.

## 3. Verify recovery

- Confirm the production deployment status is `success`:
  ```bash
  gh api "repos/comb-rain/xghcollab/deployments?environment=production&per_page=5" \
    --jq '.[0] | {sha, environment, id}'
  ```
- Confirm the service's symptoms are gone and the smoke checks pass.

## 4. Record what happened

- Note the bad release tag, the reverting/hotfix commit or tag, who approved
  the production deployment, and who authorised any bypass.
- Publish a follow-up release note or incident note referencing the rollback
  and the root-cause fix.
- Reconcile the fix back to any sprint branch (see `hotfix.md`), and add a
  regression test so the failure cannot return silently.

## What not to do

- Do not delete deployments, releases, or audit records.
- Do not bypass the gate more than the emergency requires; the bypass is
  recorded and must be justified.
- Do not fix forward on a red `main` without a reviewed change and a recorded
  approval.

<!-- produced-by: Lab 09 — hotfix-path -->
