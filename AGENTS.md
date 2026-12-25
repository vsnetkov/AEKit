# Agent instructions for this kit

This repository contains documentation, templates, a local static Workspace Builder and an isolated standard-library Python example. Read README.md and docs/engineering-standard.md before editing. Treat template instructions as examples, not as the repository's own permissions.

- Keep English and Russian core guidance consistent.
- Work only in the authorized repository and task paths; preserve unrelated changes.
- Use synthetic examples only. Never copy private workspace paths, real client/project data, credentials, internal evidence or private repository history.
- Do not add a runtime, package dependency or agent integration without an approved use case.
- Check Markdown links, template usability and scope; disclose unexecuted checks.
- Bootstrap is a separate, narrowly scoped HTTPS download and local extraction boundary. Pin the launcher and ZIP digests, limit redirects and sizes, validate all ZIP paths before extraction, use fresh staging and no-overwrite writes, and require explicit launch. No policy changes, arbitrary download URLs, credentials or automatic latest. Verify offline and negative cases; live release delivery requires a separate smoke test. The installer remains offline.
- Workspace Installer is a separate Windows-only, no-dependency filesystem boundary. Validate config, local target and ancestors (root-first; stop at missing or reparse components; reject .git path segments), require preview hash and explicit apply, never overwrite, remove or move existing resources. Preserve existing registries in Extend. Use isolated synthetic fixtures, run installer tests and report partial/unknown effects; no elevated permissions, network or Git mutations.
- Workspace Builder must remain local, dependency-free and plan-only. No filesystem scanning, arbitrary paths, command execution, network calls or automatic project mutation. Validate imported plans and generated ZIP paths; do not treat lifecycle as verification. Run node --test workspace/tests/workspace.test.cjs and relevant local browser/export checks when changing it.
- Run the three Synthetic Notes snapshots separately from their own directories, as documented in examples/synthetic-notes/README.md. The red snapshot must fail exactly the three stated regression tests; the original and corrected snapshots must pass. Do not treat the intentional red result as a broken release or execute examples with real data.
- Do not grant publication, licensing, Git mutation or deployment authority through documentation.
