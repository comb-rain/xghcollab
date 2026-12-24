# Offboarding runbook

The checklist to run when someone leaves the organization. The order matters:
**teams → organization → prove → revoke**.

## Why the order matters

Removing the organization membership first leaves team memberships dangling
and can make the next cleanup call answer 404. Removing the teams first keeps
every step traceable. Keep a copy of the leaver's token long enough to prove
their access is gone — but not longer: you cannot test an action as someone
whose token you have already revoked.

## Checklist

1. **Capture a token for the leaver** (before removing anything) so you can
   prove access is gone after removal:
   ```bash
   TEACH_TOKEN="$(gh auth token --user "$TEACHME")"
   ```
2. **Remove team memberships first** — every team the person is in:
   ```bash
   gh api --method DELETE "orgs/$ORG/teams/$TEAM_CORE/memberships/$TEACHME"
   gh api --method DELETE "orgs/$ORG/teams/$TEAM_PLATFORM/memberships/$TEACHME"
   gh api --method DELETE "orgs/$ORG/teams/$TEAM_WEB/memberships/$TEACHME"
   ```
3. **Remove the organization membership:**
   ```bash
   gh api --method DELETE "orgs/$ORG/memberships/$TEACHME"
   ```
4. **Prove the access is gone**, using the captured token:
   ```bash
   GH_TOKEN="$TEACH_TOKEN" gh api "repos/$REPO_SLUG" --jq .full_name
   ```
   On a public repository a personal token can still _read_ the repository
   because everyone can read public repositories; the proof that matters is
   that the token can no longer access organization-only resources or
   permissions (teams, settings, private repositories).
5. **Revoke the credential:**
   ```bash
   gh auth logout --user "$TEACHME"
   ```
6. **For a re-run of this training, re-invite them** (the teammate is needed
   for reviews, bypasses and code-owner approvals):
   ```bash
   gh api --method PUT "orgs/$ORG/memberships/$TEACHME" --jq .state
   gh api --method PUT "orgs/$ORG/teams/$TEAM_CORE/memberships/$TEACHME"
   gh api --method PUT "orgs/$ORG/teams/$TEAM_PLATFORM/memberships/$TEACHME"
   gh api --method PUT "orgs/$ORG/teams/$TEAM_WEB/memberships/$TEACHME"
   ```
   The organization membership stays `pending` until the invitee accepts the
   invitation in the browser.

## Access to review before removal

- teams: `team-core`, `team-platform`, `team-web`
- organization membership and role
- repository access inherited through teams (e.g. `push` on `xghcollab`,
  `triage` on `web-app`)
- repository secrets, environment approvals, or bypass-list membership

## Enterprise reality

On GitHub Enterprise with **Enterprise Managed Users (EMU)**, offboarding is
automatic when the identity provider deprovisions the user: SCIM/IdP
deprovisioning removes the account from organizations and teams. Without EMU,
"they still had access to three repositories" is a real and common incident —
hence this checklist.

<!-- produced-by: Lab 12 — governance-drill -->
