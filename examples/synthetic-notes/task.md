# Task TASK-001

## Strategy
- Objective and rationale: Reject blank titles without changing valid input or existing notes.
- Scale and profile: STANDARD / P2 (simulated maintained application)
- Risks, alternatives and non-goals: Local rule only. No packages, persistence, network, UI or real data.

## Task
- Repository, branch/worktree, base revision: Managed repo, main with unborn HEAD. Baseline content digest: 9DC59A3AA92A3C2B30F8A6DFCD722522C73882CCA90EB8DE24B34A723B529608
- Authorized paths and effects: notes.py and tests/test_notes.py only; in-memory validation.
- Forbidden actions: no persistence, network, new dependencies, commits or publication.
- Implementation slice: Add strip-based validation before append; add regression tests.
- Acceptance criteria: Blank titles raise ValueError without changing the list; valid input and existing order are preserved.
- Verification: Python standard-library unittest, synthetic strings, baseline smoke, red and green.
- Recovery and stop conditions: Retain exact baseline copies and hashes. Stop on unexpected failures.

The initial content digest refers to original/ (four tests). The baseline/ red snapshot contains the original implementation with the seven-test regression suite. The candidate/ green snapshot contains the corrected implementation with that same suite.

## Diff / handoff
- Actual candidate identity and changed files: Content digest 3A89FB0A95FD18B0977649E3145C8EB139924ACEE99E6EEDEFD277B0D4233786; notes.py and tests/test_notes.py.
- Executed checks and results: Baseline smoke 4/4 PASS; red 3 expected failures; green 7/7 PASS.
- Coverage, residual risk and unknown effects: Local in-memory behavior only; external review pending.
- Acceptance/publication authority: No publication or commit authority.
