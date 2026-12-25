# Publication checklist

AEKit is intended for open-source distribution under [MIT](../LICENSE). [AUTHORS.md](../AUTHORS.md) identifies the project initiator and maintainer. A license file is not proof of ownership of every contribution.

## Provenance and rights

The kit contains engineering guidance and templates developed from the project's own working practices, with AI-assisted drafting and editing, an isolated synthetic Python example using the standard library, a local JavaScript Workspace Builder, a Windows PowerShell Installer and an HTTPS Bootstrap. The MIT license text is included as the selected license. No application runtime, private repository history or third-party software dependency is intended to be distributed with the kit.

For each release, verify actual contents and provenance. The owner must confirm the right to distribute the material under MIT, including any employer, client or third-party restrictions, applicable notices and any known naming-rights concerns. Selection of the repository name is not trademark clearance.

## Before public visibility

- Pin the release commit and verify the full history and file inventory for private information, secrets and third-party material.
- Validate links, examples and template use in an isolated synthetic workspace; record results and limitations.
- Obtain a separate read-only review of the exact candidate and resolve release blockers.
- Confirm the maintainer, contribution terms and security reporting plan in [SECURITY.md](../SECURITY.md).
- Record owner authorization for public exposure of the exact candidate. Synchronize that candidate to the private repository and verify its remote SHA before changing visibility.

Changing visibility exposes the repository and its history; do not treat changing it back as undoing disclosure.

## Authorized launch and release

- Change visibility only after the pre-visibility requirements are satisfied and the owner explicitly approves public exposure.
- Enable GitHub private vulnerability reporting immediately after opening the repository; verify that it is enabled. GitHub provides this feature for public repositories. See [GitHub guidance](https://docs.github.com/en/code-security/how-tos/report-and-fix-vulnerabilities/report-privately).
- Verify the publicly reachable repository, license and intended commit. If reporting or other required verification fails, stop before tagging or announcing the release and resolve it with the maintainer.
- Create the version tag and release for the verified commit only after the launch checks pass. Confirm the release points to that commit.

Keep the actual approval and execution evidence separate from these reusable instructions. This checklist does not authorize or certify publication.
