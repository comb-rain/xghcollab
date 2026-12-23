# Review policy

What "approved" means in this repository, what a change request obliges the
author to do, and who may bypass the review gate.

## Who reviews what

- **Authors open pull requests; a second actor reviews them.** GitHub does not
  let an author approve their own pull request, and that restriction is the
  point: an approval means someone else read the change.
- **Reviewers are team members.** `team-core` and `team-platform` hold `push`
  on `xghcollab`; in this training the second actor is the teammate simulator
  account (`july-kuang`).
- **Reviewers read the diff and leave comments on the line.** An inline
  comment is attached to the code that may change; a message to a person is
  attached to a moment and is lost with it.
- **A request-changes review blocks the merge.** The pull request stays
  blocked until the author responds and a reviewer submits an approving
  review on the updated code.

## What "request changes" obliges the author to do

When a reviewer selects **Request changes**, the author must:

1. Reply to every review thread — either pushing a fix or explaining why the
   code is correct as written.
2. Push a commit that addresses the feedback.
3. Re-request review once the threads are resolved.

The review state is the gate: a pull request with an outstanding
changes-requested review cannot be merged. Reviewing is a state machine, not a
favour — `Request changes`, `Approve`, and `Comment` are different states with
different consequences.

## Who may bypass the gate

- **Nobody should bypass it routinely.** An organization owner or repository
  administrator can merge with `--admin` on a classic branch protection rule.
  The bypass works, but it is recorded in the audit trail and is meant for a
  genuine production emergency, not for convenience.
- **Rulesets change the calculation.** Once classic branch protection is
  replaced by a ruleset, the ruleset applies to administrators too; only the
  actors named in `bypass_actors` are exempt.
- **If an approval cannot be obtained, fix the access, not the gate.** If a
  repository has no second reviewer with permission to approve, grant the
  right team `push` access or remove that repository from the rule. Do not
  approve your own work or silently bypass the process.

## Squash-merge commit messages

A pull request title starts with `[Lab NN]`, but the commit that lands on
`main` keeps the repository's Conventional Commit rule. When squash-merging,
set the commit subject to a Conventional Commit (a `feat:`/`fix:`/`docs:`/`ci:`
line) instead of accepting the PR title as the subject.

<!-- produced-by: Lab 04 — code-review -->
