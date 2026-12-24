# AEKit — Agent Engineering Kit

**A practical, tool-agnostic engineering playbook for AI-assisted software development.**

[Русская версия](README.ru.md) · [Engineering standard](docs/engineering-standard.md) · [Templates](templates/README.md)

Status: **0.1.0 pre-publication candidate**. AEKit is intended for open-source distribution under MIT. Public release and clearance of all rights remain pending.

AI agents can accelerate implementation, but speed is not a substitute for scope, reproducibility, security or independent verification. AEKit makes these practices explicit without introducing another IDE, agent runtime, management server or mandatory dependency.

## What's included

| Resource | Purpose |
| --- | --- |
| [Engineering standard](docs/engineering-standard.md) | Workspace layouts, risk-based profiles P1–P4, Git, architecture, safety and verification |
| [Project template](templates/project/) | Starting README, AGENTS, plan, changelog and Git exclusions |
| [Task template](templates/task.md) | Define a bounded Strategy → Task → Diff change |
| [Review template](templates/review.md) | Record independent evidence and acceptance |
| [ADR template](templates/adr.md) | Capture a consequential engineering decision |
| [Worked example](examples/synthetic-notes/README.md) | Reproduce an actual synthetic red/green test cycle |

## Quick start

1. Read the [standard](docs/engineering-standard.md) and choose a profile based on the actual risk.
2. Keep your existing repository layout or select Classic/Managed for a new project.
3. Copy the relevant template files into a new workspace; never overwrite existing project rules.
4. Fill in the project passport, task scope and verification commands.
5. Explicitly load the applicable instructions into your coding agent and record the base revision or a content manifest if there is no commit.
6. Implement a bounded change, inspect its diff and have an independent reviewer assess it when warranted.

No installation is required to use the guidance and templates. The kit is plain Markdown, Git ignore templates and an optional standalone Python example (standard library only). The example was tested locally on Python 3.12.10; other platforms have not been independently tested. The guidance does not configure or enforce a sandbox, provide authorization, run tests automatically or certify a release.

## Core principles

- Purpose before implementation; adopt established tools when appropriate.
- One coherent responsibility per module; review size and cohesion rather than splitting mechanically.
- Risk determines evidence, not the number of files or steps.
- Separate implementation, verification, acceptance and deployment authority.
- Preserve user work and distinguish unknown outcomes from verified results.

## Contributing and release

English and [Russian templates](templates/ru/README.md) are available. The [worked example](examples/synthetic-notes/README.md) includes the original, failing and corrected snapshots and reproducible commands.

See [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md), [plan.md](plan.md) and [CHANGELOG.md](CHANGELOG.md).

License: [MIT](LICENSE). Author: [Валерий Снетков](AUTHORS.md). The first public release is pending rights clearance, review and approval; see the [publication checklist](docs/publication.md).
