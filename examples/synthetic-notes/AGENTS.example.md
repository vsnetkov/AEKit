# Synthetic Notes — example agent instructions

Teaching example filled for the local notes exercise. Copy and adapt it to a separate project as AGENTS.md only after confirming actual paths and authorizations. It does not grant authority inside AEKit.

- Purpose: validate note titles stored in memory. P2 / STANDARD synthetic exercise.
- Repository: the explicitly approved fixture directory (the original/ snapshot may be copied to a new project). Confirm the actual canonical root and Git state.
- TASK-001 scope: notes.py and tests/test_notes.py only. Reject empty and whitespace-only titles before appending.
- Preserve valid titles, surrounding spaces, duplicate titles and existing list order.
- No database, file persistence, UI, network, new packages or real user data.
- Run from the fixture directory: python -B -m unittest discover -s tests -v
- Do not modify the published original/, baseline/ or candidate/ snapshots. The reference red snapshot intentionally fails three tests; green must pass seven.
- Record base SHA or file hashes, diff, actual test results and skipped checks. Preserve the baseline; stop on unexpected effects.
- No commits, merges, push, publication or deployment without separate authorization.

Reference material remains in your separate AEKit copy: examples/synthetic-notes/task.md and examples/synthetic-notes/README.md (paths from the kit root, not from this fixture).
