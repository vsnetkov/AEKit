# Copy-ready prompts for AI-assisted development

[Русский](ru/prompts.md) · [Quick start](quickstart.md)

Copy one block into your agent and fill the bracketed fields. Supply the actual project instructions and context. Prompts are not permission grants, isolation controls or authority to run third-party commands. Do not paste secrets.

## Plan

Start a task or project. Output: a plan for approval, no edits.

```text
Project: [name and approved root].
Goal: [outcome].
Read the applicable AGENTS.md, README and relevant AEKit rules.
Read-only: inspect layout, Git, existing decisions and tests.
Propose P1-P4, QUICK/STANDARD/PHASED and the smallest approach:
Strategy, Task, expected Diff. State paths, prohibitions, acceptance,
verification and recovery. Do not edit or run unknown scripts.
Wait for approval.
```

## Fix

Fix a defect or implement a small feature. Output: a bounded change with evidence.

```text
Approved task: [ID, objective, base SHA or manifest].
Allowed paths and effects: [explicit scope].
Forbidden: [specific prohibitions, including unapproved commit/deploy].
Acceptance: [observable criteria].
Before editing, verify state. For a fix, reproduce the defect on
approved data; for a feature, establish baseline and expected behavior.
Implement the smallest solution; add or update regression tests.
Run agreed checks [commands]. Stop on conflicts, unexpected effects
or scope expansion. Report actual diff, commands, results, skipped
checks and residual risks.
```

## Resume

New conversation, another agent or return to a project. Output: current context, not guesses.

```text
Resume [project, task ID]. Read-only for now.
Read README, AGENTS.md, plan and applicable recent decisions.
Verify actual Git state, status, worktrees and available evidence.
If no commit exists, use a verified content-hash baseline instead.
Separate completed, incomplete and unknown work.
Propose the smallest next step, risks and missing authorizations.
Do not replay uncertain operations or change the project.
```

## Review

A separate reviewer checks the implementation. Output: findings, not fixes.

```text
Independently review [exact SHA/manifest and diff].
Task and acceptance criteria: [approved document].
Read-only; do not modify the candidate.
Compare scope, preserved behavior, security and test evidence.
Authorized verification: [commands or existing logs only].
For findings, give file/line, impact, severity and evidence.
Separate PASS, FAIL, BLOCKED and NOT RUN. No unverified PASS.
The verdict applies only to this candidate and scope, not deployment.
```

## Parallel

Two or more agents. Output: a coordination plan.

```text
Project [root], base commit [SHA]. Planning only.
Tasks [A], [B]. Inspect existing branches, worktrees and files.
Propose separate ownership, branches/worktrees and integration order.
Identify shared files, contracts and potential conflicts.
Assign one owner per shared file and separate acceptance.
Do not create branches/worktrees or merge/push without authorization.
A worktree is not a sandbox.
```

## Release

Before publication or deployment. Output: GO/NO-GO for a pinned candidate.

```text
Review release readiness for [exact SHA, target environment].
Only agreed checks; no publication or deployment.
Check diff scope, applicable tests, authorization, secrets, licenses,
dependencies, data effects, recovery and rollback.
Apply risk-appropriate controls; explain non-applicable checks.
Report blockers, unverified areas, residual risks and verdict.
Identify the exact candidate and necessary approvals.
Do not release solely because a report is green.
```

[Completed task](../examples/synthetic-notes/task.md) · [Review template](../templates/review.md) · [Engineering standard](engineering-standard.md)
