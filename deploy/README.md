# Workspace Installer for Windows

[Русский](README.ru.md) · [AEKit home](../README.md) · [Browser builder](../workspace/README.md)

Choose only the directions and tools you need. The installer creates folders, Markdown documents, optional local browser assets and a reusable JSON configuration. It is not an application deployment system, dependency manager or backup utility.

For launching a compatible published release directly from PowerShell, see [Bootstrap](bootstrap.md). This local installer remains offline.

## Run the wizard

Download the AEKit edition containing this directory, extract the **complete kit** to a separate local folder, review the scripts and double-click `setup.cmd`, or open PowerShell in the kit directory and run:

```powershell
.\setup.ps1
```

The wizard works with Windows PowerShell 5.1. It asks for language, target path (parent must exist), New or Extend, a preset, category selection, additional categories and modules. For menu selections use comma-separated numbers; Enter accepts the marked defaults; a single hyphen selects none. Select CustomTemplates to add up to eight existing UTF-8 Markdown files.

The plan lists CREATE and KEEP actions, counts and a SHA-256 digest. Type APPLY only if the target and actions are correct. Anything else cancels without writing. Use an ordinary user account with access to the chosen folder. No elevation, package installation, network access, Git commands or policy changes are requested by setup. Respect local script execution policy; if it blocks the launcher, review the source and follow your organization's approved policy. Do not disable managed controls.

## Choose a preset and personalize it

| Preset | Starting selection |
| --- | --- |
| minimal | Products, Archive and project documentation |
| developer | Products, Clients, Web, AI, infrastructure, knowledge, utilities and Archive; all standard modules |
| studio | Products, Clients, Business, Web, Media, internal studio, AI, utilities and Archive; selected planning and documentation modules |
| full | All standard directions and modules |

Core instructions, the engineering standard, license/attribution, registry/template directories and configuration storage are always included. Module files are optional: ProjectBuilder, ProjectCatalog, GitWorkflow, AgentKit, SecurityKit, ReleaseKit, RecoveryKit, DocumentationKit, CustomTemplates.

Custom categories may be an ASCII folder name (Research) or Internal/Name (Internal/Automation). They must not collide with built-ins. The [example configuration](example-config.json) shows selective modules and a custom Markdown template. The config has no executable commands or absolute target paths.

## Automate a reviewed deployment

Use an existing parent directory and a new or empty destination. These examples use a hypothetical local folder; change it to your own authorized target.

```powershell
$target = Join-Path $HOME 'MyProjects'
$plan = .\setup.ps1 -Root $target -Preset minimal -Json | ConvertFrom-Json
$plan.entries | Format-Table action,kind,path
$plan.planHash
```

The preview makes no target changes. After inspecting the plan, run in the same PowerShell environment:

```powershell
.\setup.ps1 -Root $target -Preset minimal -Apply -ExpectedPlanHash $plan.planHash
```

For a personal selection, replace `-Preset minimal` in both commands with `-Config` using an **absolute** path to a validated JSON file, e.g.:

```powershell
$config = Join-Path (Get-Location).Path 'deploy\example-config.json'
$plan = .\setup.ps1 -Root $target -Config $config -Json | ConvertFrom-Json
$plan.entries | Format-Table action,kind,path
# After review only:
.\setup.ps1 -Root $target -Config $config -Apply -ExpectedPlanHash $plan.planHash
```

Do not reuse a hash if the target, selected resources or state changed. The apply result is JSON with created paths and file hashes, kept paths, and an exact configuration filename. To retain a report, save the JSON output yourself to a separate approved file. Existing file contents are not checked except for saved content-addressed configurations. PASS_CREATED_SCOPE verifies creation/readback, not application readiness.

## Extend an existing workspace

Use `-Mode Extend` in both preview and apply. The mode requires an existing workspace; New requires an absent or empty target. Reuse the saved config from _Workspace/installer/configs/&lt;hash&gt;.json to reproduce the selection. A second Extend with the same configuration creates no extra files if all planned items exist.

Extend keeps existing files and never creates or updates the canonical root index.html, project-placement.json or project-catalog.json. Reconcile actual project placement yourself. Unselecting a category or module does **not** remove files created earlier. A new selection produces a separate content-addressed configuration; saved files are not overwritten. If a builder module is partially present, setup blocks to avoid mixing editions.

## What you get

If ProjectBuilder is selected, open _Workspace/modules/ProjectBuilder/index.html in the installed environment. It remains a separate plan-only browser tool with standard categories; custom installer categories and filtered directions are not yet synchronized to it. ProjectCatalog in New mode adds an empty static catalog and JSON plan. Neither mode discovers or moves existing repositories.

Personal templates are stored as Markdown text in UTF-8 without BOM and also included in the saved config. Do not put secrets or private customer data in them; never publish a personal config accidentally. The installed modules are guides/templates, not automatically installed agents or software services.

## Boundaries

Only fixed local Windows drives; no UNC/network share, drive root, system directories, source kit targets, Git working-tree targets, .git path segments, traversal, reserved names, reparse points or existing file/directory conflicts. Paths are checked from the drive root before probing a child; missing components stop metadata traversal. Generated paths are bounded (240 characters). Max 16 custom categories, eight Markdown templates of 16 KiB, 256 KiB config. Existing files are kept, new files use CreateNew and readback SHA-256. No automated rollback or retry on partial failure: inspect actual paths and create a fresh plan. Run without concurrent workspace changes; the installer is not a security sandbox against a malicious concurrent local process.

For contributors, run the isolated Windows integration tests with Python 3 (standard library only):

```powershell
python -B deploy/tests/test_installer.py
```

The installer itself does not require Python. Linux/macOS deployment is not supported by this edition.
