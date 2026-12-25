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

## Use your own agent on the same exercise

Create a separate empty practice directory outside AEKit. Copy the contents of original/ (notes.py and tests/) into it. Copy [AGENTS.example.md](AGENTS.example.md) as AGENTS.md and adapt the scope and actual directory. Optionally add other [project templates](../../templates/project/) without overwriting the filled AGENTS.md or existing files. If you copy the template README, remove or adapt links to any optional files you omit. Keep the AEKit reference documents in the separate kit checkout. Run the four original tests from the practice directory.

Ask your agent to plan a small change: reject empty and whitespace-only titles without modifying existing notes or valid input, including surrounding spaces and duplicates. Approve only notes.py and tests/test_notes.py, with no network, new packages or publication. Have it add negative tests first, show that they fail on the original code, then implement the fix and run all seven tests (or explain its equivalent coverage). Compare the diff and results with baseline/ and candidate/; your implementation need not be byte-identical. Do not edit the three reference snapshots.

[Planning and fix prompts](../../docs/prompts.md) · [Quick start](../../docs/quickstart.md)
