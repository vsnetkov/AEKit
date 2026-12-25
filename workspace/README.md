# Workspace Builder

[Русский](README.ru.md) | [AEKit home](../README.md)

Turn a project portfolio into a proposed folder structure, a placement registry and reusable agent instructions. No installer, server or npm dependencies.

For automated folder creation on Windows, see the separate [Workspace Installer](../deploy/README.md). The browser remains plan-only.

## Use it

Get the AEKit edition containing this directory. Extract the complete archive to a separate directory. Open `workspace/index.html` in a browser using your file manager. GitHub displays source files, not a running copy of the builder. The v0.1.0 archive does not contain this tool.

1. Choose a folder name, project purpose, Classic or Managed layout, P1–P4 profile and declared lifecycle.
2. Inspect the relative path and tree. Choose optional Managed folders only if needed.
3. Download a project ZIP or add the plan to the catalog. Copy the planning prompt into your agent; approve actual paths and operations separately.
4. Export the entire workspace ZIP from the catalog. Extract into a **new empty directory**. Verify the proposed layout and merge only authorized files into your actual workspace. Never extract over an existing project.
5. Export the catalog JSON to retain the plan. To reopen it, import that file into an empty builder catalog. There is no automatic browser persistence or filesystem inventory.

## Three practical examples

| Project | Category | Layout | Profile |
| --- | --- | --- | --- |
| TaskBoard, a product | Products/TaskBoard | Managed | P2 |
| PortfolioSite, a standalone site | Web/PortfolioSite | Classic | P1 |
| LocalDataTools, an internal tool | Internal/Data/LocalDataTools | Managed | P2 |

These are synthetic proposed projects, not running applications. Load them using the demo button to see how the catalog works. The export contains folder and document scaffolds, not executable application code.

## Base workspace

~~~text
Projects/
├── Products/
├── Clients/
├── Business/
├── Media/
├── Web/
├── Internal/
│   ├── AI/
│   ├── Data/
│   ├── Infrastructure/
│   ├── Knowledge/
│   ├── Studio/
│   └── Utilities/
├── Archive/
│   ├── Completed/
│   ├── Deprecated/
│   ├── Intake/
│   └── Recovery/
├── _Workspace/
│   ├── migration/
│   ├── registry/
│   ├── scripts/
│   ├── standards/
│   └── templates/
├── README.md
├── AGENTS.md
└── index.html
~~~

Place projects by their purpose, not by framework or programming language. Keep components of one product together. One project has one canonical root. Archive is not a destination for newly active projects. Lifecycle changes never move folders automatically.

Classic stores repository content directly in the project root. Managed stores it in repo/ and separates worktrees/, assets/, external docs/ and runtime/ only when needed. Empty src/, tests/ and repo docs/ in the generated scaffold are illustrative; adapt the technology structure rather than restructuring existing projects. Keep canonical repository documents in repo/docs. Do not duplicate them in external docs.

## Pick the controls for the risk

| Profile | Practical use |
| --- | --- |
| P1 | Bounded experiment; basic verification and a disposal/recovery plan |
| P2 | Maintained application; key tests, reproducible dependencies, setup and baseline security |
| P3 | Operational service; applicable release gates, threat review, backup/restore and rollback |
| P4 | Higher assurance; independent review, traceability, provenance and negative checks |

Layout and profile are independent. None of the choices grants privileges. Declared lifecycle (PROPOSED, RESEARCH, ACTIVE, MAINTENANCE, FROZEN, COMPLETED, DEPRECATED) is not evidence that the files exist or the application runs. Generated checks are NOT RUN.

## From folders to development

The project ZIP contains README.md, AGENTS.md, plan.md, CHANGELOG.md and .gitignore. The workspace ZIP adds common instructions, a portable engineering-standard summary, reusable project templates, a proposed placement registry, a JSON catalog and a standalone HTML catalog. The registry uses a portable AEKit schema, not a live system inventory.

Use main/master according to the real project. For parallel tasks, agree feature/, fix/, security/, experiment/, release/ or docs/ branches and separate file ownership. Worktree is not a sandbox. Creating a folder called worktrees does not create Git worktrees. Before Git operations, verify canonical paths, repository identity, status, HEAD and scope; if no commit exists, use a verified content baseline.

Use [Strategy → Task → Diff](../docs/engineering-standard.md), then risk-appropriate review and separate release approval. The [prompt library](../docs/prompts.md) and [Synthetic Notes exercise](../examples/synthetic-notes/README.md) show how to do a real task after setup.

## Limits and verification

The tool uses local HTML, CSS and JavaScript. No server, uploads, external libraries, Git command execution, filesystem scanning or automatic extraction. ZIP creation is limited to relative safe names, 100 planned projects, a 64 KiB catalog input and 8 MiB uncompressed archive output. Folder names use a conservative ASCII subset for portability. Existing private placement registries are not automatically imported. Existing source files, secrets, backups and runtime content are not collected automatically. Entered project names and settings are included in exported paths, documents, JSON and HTML; do not enter sensitive names.

For maintainers with Node installed, run from the AEKit root:

~~~bash
node --test workspace/tests/workspace.test.cjs
~~~

Browser and archive checks were performed locally on Windows/Chromium. Other browsers and operating systems have not been independently tested. Review the actual plan and paths before use.
