# Agent instructions — [Project name]

- Canonical repository: [path]
- Authorized task scope: [paths and allowed effects; confirm per task]
- Branch and worktree policy: [actual project conventions]
- Architecture and risk constraints: [specific rules]
- Verification: [verified commands and approved test environment]
- Forbidden actions and data handling: [specific boundaries]
- Acceptance: [required evidence and reviewer]

Before changes verify root and Git state. For an existing commit verify branch, HEAD, status and worktrees; for an unborn branch or an uninitialized repository record the actual state and a file-hash baseline where applicable. Preserve unrelated work. Follow Strategy → Task → Diff; report actual results and skipped checks. Do not publish, deploy, access secrets or perform destructive Git actions without applicable authorization. Worktrees are not a sandbox.
