# Code ownership

Who owns which paths, how ownership is enforced, and how to request an
exception.

## The map

`.github/CODEOWNERS` is the source of truth. **The last matching pattern
wins**, so the specific rules below override the default:

| Pattern           | Owner           | Why                                      |
| ----------------- | --------------- | ---------------------------------------- |
| `*`               | `team-platform` | Default for everything in the repository |
| `/src/domain/`    | `team-core`     | Core money logic                         |
| `/docs/runbooks/` | `team-platform` | Operational documentation                |
| `/curriculum/`    | `team-web`      | The training overlay                     |

A change to `src/domain/` matches both `*` and `/src/domain/`; the later,
more specific rule wins, so `team-core` is the owner.

## Who to ask

Open the pull request and GitHub automatically requests the owning team for
review. Members of that team can be found with:

```bash
gh api "orgs/comb-rain/teams/team-core/members" --jq '.[].login'
```

## How ownership is enforced

1. **Auto-request:** a pull request touching an owned path requests the owning
   team automatically.
2. **Native code-owner review:** classic branch protection on `main` has
   "Require review from Code Owners" enabled, so the merge stays blocked until
   a code owner approves.
3. **`codeowner-approval` CI job:** closes the gap the platform rule cannot
   express — the reviewer must be an owner **who is not the pull request
   author**. The job reads the changed files from the files API, resolves the
   owning team's members, and fails unless an approving review came from a
   team member other than the author. It runs from a checkout of the base
   branch so a pull request cannot edit the gate that checks it, and it
   re-runs on the `pull_request_review` event when an approval arrives.
4. **Branch naming:** a `branch-name` job enforces
   `^(feat|fix|docs|chore|hotfix|lab)/[a-z0-9-]+$|^dependabot/.+` on branch
   names.

### Why "not the author"

A code-owner review is about **independence**: someone from the owning team
must look at the change, and the person who wrote it cannot be that someone.
The native path rule only knows that an owner approved; it does not know
whether the owner is also the author. Without the extra check, an owner could
merge their own change to the team's code without any second pair of eyes.

## Requesting an exception

- If a path is owned by a team that does not match the code, open a pull
  request changing `.github/CODEOWNERS`; ownership changes are reviewed like
  any other code change.
- If an urgent hotfix cannot wait for a code owner, ask an organization owner
  for a recorded bypass. Bypassing is for production emergencies, is recorded
  in the audit trail, and is not a routine substitute for review.
- If no reviewer with the right access exists, fix the access (give the team
  permission) rather than bypassing the gate.

<!-- produced-by: Lab 07 — ownership-codeowners -->
