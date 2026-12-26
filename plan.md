# Plan

## Current state

AEKit is an MIT-licensed workspace and engineering kit. The v0.2.1 edition refreshes documentation only, using the same implementation as v0.2.0. See [the previous release](https://github.com/vsnetkov/AEKit/releases/tag/v0.2.0) and [CHANGELOG.md](CHANGELOG.md). The first release v0.1.0 is historical.

## Active focus

- Keep the first-launch workflow short: verified release, workspace setup, first project, agent prompt.
- Prefer the existing installer and builder; no new module without demonstrated practical need.
- Local isolated developer-preset setup and first synthetic project export/placement verified. Bilingual onboarding revised in the documentation-only v0.2.1 edition.
- Consider installer/builder category synchronization only after practical use confirms the need.

## Historical development notes (through v0.2.0)

- Make the first page explain the audience, problem, benefits and how to start.
- Add bilingual quick starts, reusable prompts, filled examples and an adoption path for new and existing projects.
- Clarify the four low-priority editorial findings from the initial review.
- Verify navigation, UTF-8, unchanged example code and actual use of copied templates; record limitations.
- Completed: corrected the v0.1.0 release description as metadata only; verified exact UTF-8 readback and unchanged tag.
- Refine the onboarding download and copy paths based on independent review. Review the exact corrected candidate and separately approve any commit, push and new version.

- Added a local Workspace Builder with purpose-based layout, portable project plans, JSON catalog and ZIP starter scaffolds. Local verification completed; independent acceptance of this changed candidate remains pending.
- Keep the existing practical onboarding and synthetic example. Review the full candidate and explicitly approve any commit, push or release.

- Added Windows Workspace Installer: presets, selectable categories/modules, personal Markdown, reusable config, plan-hash approval and create-only application. Local verification completed; independent review remains pending.
- Added a version- and hash-pinned PowerShell Bootstrap with offline archive verification and a release-command template. Local verification completed; independent acceptance and live compatible release delivery remain pending.
- Future work: synchronize installer configuration with browser builder; consider Linux/macOS only when requested. Hosted service, automatic filesystem inventory, software/package installation and agent runtime remain deferred.

For each release follow [the publication checklist](docs/publication.md) and [SECURITY.md](SECURITY.md).
