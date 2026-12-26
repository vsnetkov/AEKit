# AEKit — Agent Engineering Kit

**A ready-to-use project structure and workspace for AI-assisted development.**

AEKit helps you organize products, client projects, websites, internal tools and experiments on one computer. Choose the directions you need; the installer creates folders, shared instructions, templates and a placement registry. For each new project, use the builder to get a starter structure and a prompt for your coding agent.

For vibe coders, solo developers and small teams using Codex, OpenCode, Claude Code or other agents. AEKit is free, MIT-licensed and requires no separate subscription.

[Русский](README.ru.md) · [PowerShell setup](deploy/README.md) · [Project builder](workspace/README.md) · [Quick start](docs/quickstart.md)

## 1. What you get after setup

For example, choose the Full preset, add your own Lab category and approve creation in the wizard. This is the structure of the new workspace (Projects is an example root; choose your own path).

~~~text
Projects/
├── Products/              Your own products and services
├── Clients/               Client projects
├── Business/              Business projects
├── Web/                   Standalone websites
├── Media/                 Photo, video and media projects
├── Internal/              Tools for your own operations
│   ├── AI/
│   ├── Data/
│   ├── Infrastructure/
│   ├── Knowledge/
│   ├── Studio/
│   └── Utilities/
├── Lab/                   Custom research category
├── Archive/
│   ├── Completed/
│   ├── Deprecated/
│   ├── Intake/
│   └── Recovery/
├── _Workspace/
│   ├── standards/         Standard and placement registry
│   ├── templates/         Project and task templates
│   ├── registry/          JSON project catalog
│   ├── modules/           Selected modules
│   ├── installer/         Saved configurations
│   ├── migration/
│   └── scripts/
├── README.md              Workspace overview
├── AGENTS.md              Shared agent instructions
└── index.html             Local project catalog
~~~

Organize projects by purpose, not by programming language. Keep the web, backend, mobile and other components of one product together.

The catalog in this example starts empty; Lab is a user-defined category. The installer prepares the workspace, not the applications shown below. Exclude unneeded directions and modules or add your own categories and Markdown templates. For example, Minimal keeps Products, Archive and the workspace core.

## 2. How each project is organized

### Small project: Classic

For example, the PortfolioSite website. The builder exports a ZIP scaffold with source folders and documents in one root (the source and test folders start empty).

~~~text
Projects/Web/PortfolioSite/
├── src/
├── tests/
├── docs/
├── AGENTS.md
├── README.md
├── CHANGELOG.md
├── plan.md
└── .gitignore
~~~

### Larger project: Managed

For example, your TaskBoard service. This layout separates the main repository from working materials, temporary files and operational data.

~~~text
Projects/Products/TaskBoard/
├── repo/                  Main repository
│   ├── src/
│   ├── tests/
│   ├── docs/
│   ├── AGENTS.md
│   ├── README.md
│   ├── CHANGELOG.md
│   ├── plan.md
│   └── .gitignore
├── worktrees/              Parallel tasks (optional)
├── assets/                 Materials (optional)
├── docs/                   External materials (optional)
├── runtime/                Local data (optional)
├── work/                   Scratch work *
├── artifacts/              Build and verification outputs *
├── backups/                Local copies *
├── logs/                   Logs *
├── tmp/                    Temporary files *
└── archive/                Historical materials *
~~~

The builder generates repo/ and the selected worktrees/, assets/, docs/ and runtime/. Starred directories are recommended extensions for complex projects; add them manually only when needed. Do not duplicate canonical repo/docs/ in external docs/. An empty worktrees/ folder is not a Git worktree. Local backups/ do not replace independent backups.

Classic and Managed are placement options, not a requirement to restructure existing projects. Adapt the inner src/ layout to your stack.

## 3. What comes with the kit

| Resource | Practical use |
| --- | --- |
| README.md | Project purpose, setup and verification |
| AGENTS.md | Persistent instructions, task boundaries and prohibited actions |
| plan.md | Current tasks, decisions and unfinished work |
| CHANGELOG.md | Record of completed changes |
| P1–P4 engineering standard | Controls proportional to project risk |
| Templates and prompts | Planning, implementation, review, ADRs and acceptance |
| Catalog and registry | Proposed project placement, ZIP and JSON export |

In New mode with ProjectCatalog selected, the installer creates an empty local catalog and registries. Use the separate Workspace Builder to populate plans for standard categories. Custom installer categories are not yet synchronized to the builder. Extend preserves existing documents and registries; it does not automatically create or update the canonical registries.

## 4. How to start

1. **Get AEKit.** This guide covers v0.2.1 and the same v0.2.0 installer and builder. If you already have a verified full local kit, use it. Otherwise choose a published compatible edition from [GitHub Releases](https://github.com/vsnetkov/AEKit/releases) and copy its complete PowerShell Bootstrap block, which verifies the pinned script and archive hashes. Alternatively, download the matching full ZIP, verify its published SHA-256, extract it to a separate directory and double-click `setup.cmd`. Until v0.2.1 is published, use v0.2.0 for online installation; use unpublished candidates only as reviewed local archives.
2. **Prepare a workspace.** In the wizard choose New, a new empty local destination and the Developer preset (keep ProjectBuilder). Review the planned paths and type APPLY only if correct. Use Extend for an existing workspace. The [installer guide](deploy/README.md) explains the choices.
3. **Create your first project.** Open `_Workspace/modules/ProjectBuilder/index.html` in the installed workspace. For example, enter PortfolioSite, choose Web, Classic, P2 and PROPOSED. Inspect the plan, download the project ZIP and extract it to a separate empty directory. Copy only the new project folder to the reviewed destination; never extract over an existing workspace. Add the plan to the builder catalog and save its JSON separately if needed.
4. **Start development.** Open the new project folder in your coding agent and pass it the generated planning prompt. Adapt README.md and AGENTS.md to your real task. Approve the scope and checks before changes.

[Detailed quick start](docs/quickstart.md) · [Bootstrap guide](deploy/bootstrap.md) · [Workspace Builder guide](workspace/README.md)

![Actual workspace builder on a synthetic project](workspace/preview-en.png)

The kit does not install applications, run agents, initialize Git, scan disks or synchronize the installed registry automatically. The builder is plan-only; custom installer categories are not yet synchronized to it.

## Why use it?

| A common problem | What AEKit helps you do |
| --- | --- |
| The agent forgets decisions between sessions | Keep project rules in AGENTS.md and decisions in docs |
| A small fix changes unrelated files | Define allowed paths and forbidden effects before implementation |
| "Done" without evidence | Ask for actual tests, a diff and explicit skipped checks |
| Two agents touch the same code | Coordinate branches, working trees and ownership |
| An experiment grows into a real service | Increase engineering controls as the risk increases |

For solo builders, vibe coders, experienced developers and small teams using tools such as Codex, OpenCode or Claude Code. The kit is tool-agnostic: explicitly load applicable instructions into whichever agent you use. It does not configure those tools automatically.

## Start with one task

1. Follow the [quick start](docs/quickstart.md) for a new project, or adopt the guidance in your existing project without restructuring it.
2. Review and adapt the generated or existing AGENTS.md, especially scope, forbidden actions and actual verification commands. Do not overwrite existing instructions.
3. Pick one small task and use this prompt in your coding agent:

> Read the applicable AGENTS.md and project README. Inspect the current state without changing files. Propose the smallest fix for my task, the allowed paths, tests and stop conditions. After my approval, implement only that scope. Report the actual diff, test results and any checks not run. Do not commit or deploy without authorization.

4. Review the plan, approve the actual scope, and check the result against the acceptance criteria.

[Detailed quick start: new or existing project](docs/quickstart.md) · [All prompts](docs/prompts.md)

## See a real, reproducible example

[Synthetic Notes](examples/synthetic-notes/README.md) demonstrates a tiny Python task: reject blank note titles without changing valid input or existing notes. It includes the original implementation, a deliberately failing regression snapshot, the correction, and the completed task record.

| Snapshot | Recorded local result |
| --- | --- |
| Original | 4/4 passed |
| RED: regression tests on old implementation | 3 expected failures out of 7 |
| GREEN: corrected implementation | 7/7 passed |

Run the snapshots separately using Python's standard library. See the [filled AGENTS example](examples/synthetic-notes/AGENTS.example.md) and [completed task](examples/synthetic-notes/task.md). The numbers are from a synthetic Windows/Python 3.12.10 pilot, not a productivity benchmark.

## Choose only the guidance you need

| Resource | Use it when |
| --- | --- |
| [Quick start](docs/quickstart.md) | Starting or adopting AEKit |
| [Prompt library](docs/prompts.md) | Planning, fixing bugs, resuming, reviewing, parallel work or releasing |
| [Templates EN](templates/README.md) / [RU](templates/ru/README.md) | Creating reusable project and task instructions |
| [Engineering standard](docs/engineering-standard.md) | Choosing P1–P4 risk profiles, layout, Git and safety rules |
| [Worked example](examples/synthetic-notes/README.md) | Reproducing Strategy → Task → Diff with tests |

Start with a small workflow. P1 is an experiment, P2 an ordinary maintained project, P3 an operational service, P4 higher assurance. Use stronger controls where actual risk requires them. AEKit provides guidance, not a sandbox, an authorization system or a security guarantee.

[Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [Plan](plan.md) · [Changelog](CHANGELOG.md)

[MIT license](LICENSE) · [Author and maintainer](AUTHORS.md)
