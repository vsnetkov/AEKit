# Quick start: your first task with AEKit

[Русский](ru/quickstart.md) · [Home](../README.md) · [Prompts](prompts.md)

## 1. Get the kit

Use the same edition as this guide. If you already have a local checkout containing this file, keep it. If reading this guide on GitHub's main branch, choose Code → Download ZIP and extract to a separate directory, or, if Git is installed, run in a directory that does not already contain AEKit:

```bash
git clone https://github.com/vsnetkov/AEKit.git
```

The clone command downloads the current default branch. If reading a tagged edition containing this guide, use the matching archive from [GitHub Releases](https://github.com/vsnetkov/AEKit/releases) instead. The v0.1.0 archive predates this guide and does not include the prompt library or filled examples. No installation of AEKit is needed. A text editor is enough for the guidance; the Synthetic Notes test example requires Python (3.12.10 is the locally tested version).

## 2. New project: start small

Suppose you are building a local notes catalog with no accounts or database. Choose P2 if you intend to maintain it, or P1 for a disposable experiment. For one agent, Classic (one project directory and one Git working tree) is usually enough. Managed can help with concurrent tasks.

In a new separate project directory, create README.md and AGENTS.md from the [English templates](../templates/project/). Copy only the files you need, not all of AEKit. Fill in the project purpose, constraints and actual verification commands. Add plan.md, CHANGELOG.md and .gitignore when useful; remove or adapt links in the copied README to any files you omit. Inspect Git ignore rules before staging.

See the [filled AGENTS example](../examples/synthetic-notes/AGENTS.example.md). It is a teaching example, not a permission grant. Adapt the path, commands and allowed effects. If Git has not been initialized, do not invent a commit; approve initialization separately.

Open your project in your coding agent. Explicitly supply the applicable standard (or relevant rules) and project instructions. Do not give the agent access to all neighboring projects. Begin with the [planning prompt](prompts.md#plan).

## 3. Existing project: adopt without restructuring

For an existing site or app, have the agent first inspect its layout, Git state, local rules and available checks without writing. Preserve existing AGENTS.md, architecture and conventions. Adapt the template if instructions are missing; otherwise fill only real gaps. Do not overwrite existing rules. Review changes with the project owner.

Example task: reject blank feedback input without changing authentication, storage or dependencies. Identify the exact paths after inspection rather than inventing them. Use the [task template](../templates/task.md). Agree on observable criteria: empty/whitespace input rejected, valid input behaves as before, existing checks still pass.

Before editing, record the base Git SHA or a content-hash manifest if no commit exists. Preserve unrelated work and stop on conflicts or unexpected scope expansion.

## 4. Execute Strategy → Task → Diff

**Strategy:** agree on the problem and non-goals.

**Task:** agree on paths, acceptance criteria, verification and recovery.

**Diff:** compare the actual change with the scope. Ask for commands, results, skipped checks and residual risk. "It works" is not evidence.

When needed, hand the exact candidate to a separate read-only reviewer. For concurrent work assign distinct tasks, branches or worktrees and file ownership. Do not create branches, commits or worktrees automatically. Before publication separately verify the exact version, risks, recovery and authority.

See the [prompt library](prompts.md) for ready-to-adapt instructions.

## 5. Try it yourself

Open [Synthetic Notes](../examples/synthetic-notes/README.md). From the AEKit directory, select one snapshot, for example:

```bash
cd examples/synthetic-notes/candidate
python -B -m unittest discover -s tests -v
```

Expect 7/7 tests to pass. Then open original and baseline separately and run the same command in each directory. Original passes four tests; baseline has three intentional regression failures (exit 1). The snapshots are independent. Do not run aggregate discovery from the AEKit root.

Compare notes.py in baseline and candidate and read the [completed task](../examples/synthetic-notes/task.md). The example shows how an initial state, criteria and tests help verify an agent's work, not an automatic bug-fixing system.

## After the first task

Keep an up-to-date AGENTS.md, an agreed task scope, a verifiable diff and an honest test report. Avoid ceremony for its own sake. For real data, payments, authentication or production services, read the [engineering standard](engineering-standard.md) and apply additional risk-appropriate controls.
