# Bootstrap: start AEKit from PowerShell

[Русский](bootstrap.ru.md) · [Installer](README.md) · [AEKit home](../README.md)

Bootstrap downloads a fixed AEKit version, verifies its SHA-256, extracts the verified package to a new temporary directory and optionally opens the existing interactive setup wizard. No Git, Python, Node.js, Docker or administrator privileges are required for use. Windows PowerShell 5.1 on a supported Windows installation is the target.

## One-command start

For an edition that publishes a bootstrap-compatible ZIP, use the complete PowerShell command supplied in that edition's release notes. The entire script block is one invocation. It downloads the bootstrap script from the fixed release tag, verifies its separately pinned SHA-256 before execution, and passes the independently pinned ZIP hash to it. Do not copy a command from an untrusted source or replace the hashes with values from an untrusted download.

The first AEKit v0.1.0 release does **not** contain Bootstrap or the required named ZIP asset. Do not run an old release URL or a placeholder command. The maintainer template is [release-command.template.ps1](release-command.template.ps1); it intentionally refuses to run until all release values are filled.

The wizard still asks for the target, categories, modules, personal templates and final APPLY confirmation. Downloading and preparing the kit does not itself create a workspace.

## Already have a verified bootstrap script?

Save the bootstrap script locally and verify it against the release's trusted script hash. Then run the script with the exact version and ZIP hash from that release:

~~~powershell
$version = 'vX.Y.Z' # Replace with the published compatible version.
$expectedZipHash = '64_HEX_CHARACTERS_FROM_TRUSTED_RELEASE'
.\bootstrap.ps1 -Version $version -Sha256 $expectedZipHash -Launch
~~~

These are placeholders, not an active download command. Omit -Launch to prepare only. The default destination is a unique directory under your local temporary directory. An optional -StagingParent accepts an existing suitable local directory.

## Offline installation

If the verified release archive is already downloaded, use the same trusted ZIP hash:

~~~powershell
$archive = 'D:\Downloads\AEKit-vX.Y.Z.zip'
.\bootstrap.ps1 -ArchivePath $archive -Sha256 $expectedZipHash -Launch
~~~

The hash must come from the trusted release information, not merely from hashing the untrusted file you just downloaded. Bootstrap does not accept arbitrary download URLs or automatically select latest. The expected release asset name is AEKit-vX.Y.Z.zip, with files rooted at AEKit/.

## Controls and limits

Both stages use HTTPS and pinned SHA-256 hashes. The release archive download accepts the fixed GitHub release URL and limited GitHub asset-delivery redirects, without cookies, default credentials or an arbitrary proxy. The launcher fetch uses a fixed raw GitHub URL without redirects. Direct internet access may be required. Downloads are bounded; the archive limit is 16 MiB, expanded data 64 MiB, and 512 ZIP entries.

Bootstrap validates archive paths and entry types before extraction, refuses traversal, duplicate case-insensitive paths, unsafe Windows names, .git segments, reparse points, and file/parent conflicts. Local components are checked root-first before probing descendants; missing components stop metadata traversal. It writes into a fresh staging directory, uses no-overwrite file creation and checks extracted file bytes. On failure it stops, keeps any staging directory for inspection and does not retry or remove files automatically.

There is no execution-policy change, elevation, Unblock-File or execution of downloaded text before verification. Respect your organization's policy. Hash pinning checks identity against expected bytes; it is not Authenticode signing or protection against a compromised trusted release source. This tool is not a sandbox against malicious concurrent local processes.

An installer exit code of zero can mean cancellation or completed setup. Inspect the installer report; the bootstrap does not claim that a project exists or runs.

## Publishing a compatible edition (maintainers)

After independent review and separate owner release approval, pin the exact commit and produce a ZIP containing only its reviewed files under AEKit/. Name it AEKit-vX.Y.Z.zip. Verify the archive offline using Bootstrap and compare every entry to the reviewed manifest. Record the ZIP hash and the bootstrap.ps1 hash from that exact commit.

Fill all three tokens in the release-command template with the tag and both digests. Publish the exact asset and include the filled command and hashes in the release notes. Verify the public tag, raw script bytes, asset bytes and a real online smoke test before promoting the command. Do not move an existing tag or silently replace its asset. No claim of live compatibility is made until that test is completed.

Local negative tests: from the complete kit, use Python 3 standard library for contributor tests only:

~~~powershell
python -B deploy/tests/test_bootstrap.py
~~~
