# Release runbook

What happens when a change is merged to `main`, how a production deployment
is approved, and what to do if a release goes wrong.

## The pipeline

`.github/workflows/release.yml` runs on every push to `main` (and can be
started by hand with `workflow_dispatch`):

1. **build** — installs dependencies, runs `pnpm build`, packages `dist` and
   `package.json` into `release.tar.gz`, and uploads the tarball as a workflow
   artifact.
2. **deploy staging** — names `environment: staging` and runs automatically.
   Staging accepts deployments only from protected branches, and `main` is
   protected.
3. **deploy production** — names `environment: production`. Production has
   required reviewers and a custom deployment branch policy limited to
   `main`, so the workflow pauses in **waiting** state until a reviewer
   approves the deployment.

## Approving or rejecting a production deployment

1. Open the workflow run in the repository's **Actions** tab (workflow
   **Release**), or list runs:
   ```bash
   gh run list --repo comb-rain/xghcollab --workflow release.yml
   ```
2. The production job shows **Waiting for approval**. Review what is being
   deployed (the commit and the artifact), then:
   - **Approve** to let the deployment proceed, or
   - **Reject** to cancel it — use this whenever the deploy was triggered by
     accident. Rejecting is a normal, expected action, not a failure.
3. From the CLI the pending deployment can be listed and approved with the
   Actions API:
   ```bash
   gh api "repos/comb-rain/xghcollab/actions/runs/<run-id>/pending_deployments"
   ```
   Approving requires the reviewer named on the environment (`july-kuang`).

## Publishing a release

After the production deployment succeeds, publish a GitHub Release for the
shipped version:

```bash
gh release create v0.1.0 --generate-notes --title "v0.1.0" --repo comb-rain/xghcollab
```

The release notes are generated from the commits since the last release.

## When a release goes wrong

- Do not edit the production deployment history; it is the audit record.
- Follow the hotfix path (see `hotfix.md` and `rollback.md`) to restore a good
  state, or re-run the Release workflow from a known-good `main` commit.
- If a release was started by mistake, **reject** the pending production
  deployment rather than approving and reverting it.

<!-- produced-by: Lab 08 — release-environments -->
