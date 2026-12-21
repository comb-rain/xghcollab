# Your first week at Northwind Trading

Welcome. This guide covers how access works here, what each team is for, which
repositories exist, and how to get a change reviewed.

## How to get access

Access is granted to **teams**, not to individuals. Ask an organization owner
to add you to the team that matches your work; you will receive an email (or an
invitation at the organization's invitation page) and must accept it before
your membership becomes active. If two-factor authentication is required,
complete that prompt as part of accepting.

Every permission in this organization comes from team membership. When you
leave a team, its permissions disappear with it — that is the point, and it
makes offboarding a single action.

## What a team is

A team is a named group of people that holds permissions on repositories.
Nobody is granted repository access directly; we grant it to a team and add
people to the team. That keeps access auditable and revocable in one place.

We have three teams:

- **team-core** — Core money logic. Has `push` access to the lab repository
  `xghcollab`. Members: your account and the teammate simulator.
- **team-platform** — Platform and APIs. Also has `push` on `xghcollab`.
  Members: your account and the teammate simulator.
- **team-web** — Web clients. Has only `triage` on `web-app`. Members: the
  teammate simulator only — the learner is deliberately not on this team so
  the permission boundary can be tested.

## Which repositories exist and who owns each

All repositories belong to the organization rather than to an individual:

- **`xghcollab`** — the training repository. `team-core` and `team-platform`
  have `push`; `team-web` has no access.
- **`web-app`** — the web client. `team-web` has `triage` only (it can label
  and manage issues, but cannot push code or create branches).
- **`shared-lib`** — shared code for reuse across teams.
- **`platform-api`** — a fork of `web-app`, used for the InnerSource
  cross-repository contribution exercise, with issues enabled.

## How to get a change reviewed

1. Create a branch from `main` and make your change there.
2. Push the branch and open a pull request against `main`.
3. Ask someone **other than the author** to review it — GitHub will not let an
   author approve their own pull request. The teammate simulator account is
   used to play the reviewer role.
4. Once the review is approved, merge the pull request.

Note from the least-privilege drill: with no branch protection in place yet,
any account with `push` can merge a pull request (even with `--admin`), and
anyone with only `triage` cannot change settings or create branches. That is
why branch rules and required reviews are added in later labs — the platform
must enforce the process, not rely on people remembering it.

## Least-privilege drill observations

Attempted as the teammate simulator (`triage` on `web-app`, `push` on
`xghcollab` through `team-core`):

- **a. Push a branch to `xghcollab`** — succeeded, because `team-core` grants
  `push`.
- **b. Merge a pull request with `--admin`** — succeeded. Write access is
  enough to merge when no branch rules exist, which is exactly what later
  labs fix.
- **c. Change repository settings** — refused with 404; the teammate is not
  an organization owner or repository admin.
- **d. Create a branch in `web-app`** — refused with 404; `triage` is not
  write access.

What surprised me: merging a pull request required no review at all once a
team had push access. Without enforced rules, a permission table is only a
suggestion.

<!-- produced-by: Lab 00 — setup -->
