# Plan

## Completed local stages

Goal: a dependency-free local candidate for a public engineering playbook, with reusable guidance and templates. No application runtime, private repository import or automatic agent execution.

- AEK-INIT-01: initial documentation candidate.
- AEK-REVIEW-01: documentary review; publication remained blocked.
- AEK-PILOT-01: local synthetic Managed/P2 pilot, baseline 4/4, red with 3 expected failures, green 7/7; external independent review pending.
- AEK-DOC-02: R2 includes bilingual templates, fresh Git guidance, scoped ignore rules and the reproducible example. See the local verification record for actual check outcomes.
- AEK-REVIEW-02: documentary review of R2; public release remained blocked.
- AEK-LICENSE-GIT-01: prepared MIT and author credit, selected AEKit and prepared a clean local Git baseline.
- AEK-PUBLISH-PRIVATE-01: verified initial private GitHub transfer.
- AEK-FINALIZE-01: prepared publication guidance and security reporting instructions; exact candidate acceptance remains a separate decision.

## Next release gates

- Confirm rights to distribute the candidate under MIT, including any employer/client or third-party rights; resolve any known naming issues.
- Verify exact candidate, test evidence, public-safe content and independent review.
- Obtain explicit approval of the public exposure of the reviewed commit; synchronize that commit to private GitHub first.
- After approved visibility change, enable and verify private vulnerability reporting before the versioned release; see docs/publication.md.
- Publish the v0.1.0 tag/release only after these gates pass.

Future changes should be driven by actual users. A CLI, installer, profile engine, GUI and agent integrations are deferred until concrete demand is demonstrated.
