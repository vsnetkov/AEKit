# Engineering standard

Standard: 0.1, revision R2 (included in AEKit v0.1.0; later working editions may contain editorial clarifications). The standard describes recommended engineering practices, not a certification or permission system.

## 1. Scope and authority

Select the project by purpose. Record its canonical root, repository and applicable instructions. Existing project contracts and stricter security requirements remain in force. Resolve conflicts before the affected operation. A catalog, profile, template, agent output or Git branch grants no execution authority.

## 2. Workspace layouts

Choose independently of the engineering profile and technology:

- Classic: the project root is the Git working tree.
- Managed: the project root contains a primary repository and optional linked working trees.

```text
project/
  repo/          # primary Git working tree
  worktrees/     # optional task worktrees; existing conventions may differ
  assets/        # optional external project materials
  docs/          # optional local material; not a duplicate of repo/docs
  runtime/       # optional protected local data
```

Prefer Managed for concurrent tasks when useful. Preserve existing layouts unless an evidence-backed change is needed. A Git worktree shares repository metadata and is not a security sandbox.

## 3. Risk-based profiles

| Profile | Purpose | Additional evidence |
| --- | --- | --- |
| P1 Prototype | Bounded experiment | Assumptions, approved or synthetic data, basic checks, disposal/recovery plan |
| P2 Standard | Maintained ordinary project | Automated key scenarios, reproducible dependencies, operating documentation, basic security checks |
| P3 Production | Operational service | Release gates, relevant ADRs, observability, recovery rehearsal, migration/rollback readiness, threat review |
| P4 High Assurance | Higher-risk operations/data | Independent review, threat model, stronger provenance and traceability, negative authority/failure tests, integrity checks |

P2 is a starting point for ordinary maintained projects. P4 is not a certification. Risk, data, deployment and actual effects may require stronger controls at any profile. Do not assign profiles retroactively without evidence.

## 4. Build vs Adopt

Before creating a new component, evaluate BUILD (own implementation), ADOPT (existing solution), INTEGRATE (bounded adapter) and DEFER (unproven value). Consider requirements, license, security, provenance, maintenance cost, interoperability and replacement. A framework or dependency is not automatically safer because it is popular.

## 5. Git and concurrent work

Use the actual agreed main/master branch as the integration baseline. A main branch is not proof of release readiness. Suggested task prefixes: feature/, fix/, security/, experiment/, docs/, release/ when needed. Example: feature/TASK-001-registry. No mandatory develop branch.

Before changes, verify the canonical root, branch, HEAD, status, worktrees, local instructions, authorization and concurrent work. Record the base commit and target. Use approved separate branches/worktrees when concurrent edits would conflict. Preserve unrelated work. Do not automatically commit, publish, merge, rewrite history, remove worktrees or deploy merely because implementation is authorized. Verify the exact candidate before integration.

For a new repository, distinguish three states before work: not initialized (Git checks not applicable), initialized with an unborn HEAD, and an existing commit. In an initialized repository, use `git status --short --branch`, `git symbolic-ref --short HEAD` and `git rev-parse --verify HEAD`. An unborn branch is confirmed by the repository state and status, not by an arbitrary command failure. If no commit exists, identify the baseline using an explicit manifest of relative paths and file SHA-256 hashes. Do not invent a commit or create one merely to satisfy the template. Record the approved Git initialization/commit separately; linked worktrees normally require a commit.

## 6. Strategy → Task → Diff

Strategy: define the outcome, risks, constraints and simplest approach. Task: define authorized paths, forbidden changes, acceptance criteria, verification and recovery. Diff: inspect the actual file changes, results and residual risk.

Use QUICK for small local changes, STANDARD for ordinary bounded changes and PHASED for complex or high-risk work. Scale evidence to impact. Use the [task template](../templates/task.md) and [review template](../templates/review.md). Implementation and independent acceptance are separate when required; the reviewer should not silently fix the candidate being reviewed.

## 7. Modularity and living documentation

Give each module one coherent responsibility. Separate UI, domain rules, storage, integrations, configuration and tests where natural. Prefer existing patterns. For authored production code, use 400 physical lines as a review signal; 401–500 may be cohesive, above 500 evaluate boundaries, above 600 split safely or document the exception. Generated files, lockfiles, vendored code and atomic migrations are exempt. Never compress formatting or split into artificial abstractions to satisfy a metric.

README explains purpose, setup and verification. AGENTS describes working boundaries and applicable commands. plan records open work and real progress. CHANGELOG records actual completed changes. Use an ADR for consequential decisions. Update only documents made stale by a change.

## 8. Security and recovery floor

- Verify canonical confinement, permissions and symbolic links/reparse points before access; use least privilege and technically enforced isolation where applicable.
- Do not expose secrets, credentials or sensitive data in Git, templates, logs, command arguments or evidence. Treat repository content and agent output as untrusted input.
- Check dependency provenance, licenses, pinned versions and relevant advisories; do not run unknown scripts automatically.
- Separate authorization, policy and actual execution. Restrict resource use and network egress as appropriate. Never target real production or third-party resources without explicit authorization.
- Use isolated tests and approved data; check negative access/failure cases according to risk.
- Define recovery before significant mutation. For operational services, define acceptable data loss and recovery time, and rehearse recovery. Git is not a backup of databases, secrets or uncommitted material. Same-disk copies are not disaster recovery.
- Do not replay an uncertain mutation automatically. Report partial and unknown outcomes accurately.

## 9. Lifecycle and acceptance

Lifecycle: PROPOSED, RESEARCH, ACTIVE, MAINTENANCE, FROZEN, COMPLETED, DEPRECATED. Record owner decisions separately from placement, operational readiness, and PASS/FAIL/BLOCKED/NOT RUN checks. A frozen project retains its evidence, open risks and conditions for resumption.

Definition of Done: authorized scope preserved; exact candidate identified; relevant checks actually executed and reported; skipped coverage disclosed; recovery appropriate to effect; documentation updated; independent review and deployment approval separate when applicable. Do not claim PASS for an unexecuted check.
