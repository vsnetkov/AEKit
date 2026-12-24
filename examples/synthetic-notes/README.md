# Worked example: Synthetic Notes

P2 / STANDARD. Synthetic strings and an in-memory list; Python 3.12.10 standard library only. No packages, network, database or production access.

## Setup

Classic uses the project root as the Git repository. Managed uses a project/repo folder and optional worktrees. Copy the project templates into a new workspace without overwriting existing files. Fill the project passport and authorization. A new repository has an unborn HEAD until its first commit: record exact initial file hashes instead of inventing a commit. Do not create a commit or worktree without applicable authorization.

## Reproduce

From each of original/, baseline/ and candidate/, run:

    python -B -m unittest discover -s tests -v

Original: expect 4 tests, all pass, exit 0. This is the initial source/test manifest referenced in task.md. The baseline/ snapshot retains the same implementation with three added regression tests.

Baseline: expect 7 tests, 3 regression failures, exit 1. Candidate: expect 7/7 pass, exit 0. The same seven tests are present in both folders. The candidate rejects blank strings before mutating the list.

Local results: original smoke 4/4; red 4 passed and 3 expected failures; green 7/7. The original, red and green snapshots were rerun locally with the expected results. This is a local synthetic result, not a release or independent review.

Candidate digest: 3A89FB0A95FD18B0977649E3145C8EB139924ACEE99E6EEDEFD277B0D4233786 (SHA-256 of sorted relative file names, tab, uppercase file SHA-256, LF).

See [task.md](task.md).
