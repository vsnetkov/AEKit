# Quick start: from an empty workspace to your first project

[Русский](ru/quickstart.md) · [Home](../README.md) · [Prompts](prompts.md)

## 1. Get the kit

This guide covers v0.2.1 and the same v0.2.0 installer and builder. If you already have a verified full local kit, use it. Otherwise choose a published compatible edition from [GitHub Releases](https://github.com/vsnetkov/AEKit/releases) and copy its complete PowerShell Bootstrap block, which verifies the pinned script and archive hashes. Alternatively, download the matching full ZIP, verify its published SHA-256, extract it to a separate directory and double-click `setup.cmd`. Until v0.2.1 is published, use v0.2.0 for online installation; use unpublished candidates only as reviewed local archives. See [Bootstrap](../deploy/bootstrap.md) and [Installer](../deploy/README.md).

## 2. New workspace and first project

1. In the wizard choose New, a new empty local target and the Developer preset with ProjectBuilder selected. Review the plan before typing APPLY.
2. Open `_Workspace/modules/ProjectBuilder/index.html` inside the new workspace. Enter PortfolioSite, category Web, layout Classic, profile P2, lifecycle PROPOSED.
3. Inspect the path and tree. Download the project ZIP. Extract it to a separate empty directory, then copy only the new PortfolioSite folder into the approved Web directory of your workspace. Never extract over an existing workspace. Add the plan to the builder catalog and export its JSON separately for reuse.
4. Open the new project folder in your coding agent. Adapt README.md, AGENTS.md and actual verification commands to your project, and pass the generated planning prompt. Approve Git initialization separately if needed. Start with one bounded task.

The builder exports plans and scaffolds, not a running application. Its catalog is not automatically synchronized with the installed workspace registry, and custom installer categories are not synchronized to the builder. Do not overwrite registries with proposed exports. See the [Builder guide](../workspace/README.md).

For another operating system or an existing project, the [templates](../templates/project/) and standalone browser builder can be used without the Windows installer. Preserve existing instructions and architecture. The [filled AGENTS example](../examples/synthetic-notes/AGENTS.example.md) is a teaching example, not a permission grant. Limit agent access to the project.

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
