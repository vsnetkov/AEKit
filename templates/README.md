# Templates

[Русские шаблоны](ru/README.md)

Copy only the files needed for your project. Never overwrite existing instructions or execute commands merely because a template contains them.

- [project/](project/) — starting repository documentation.
- [task.md](task.md) — a bounded implementation task.
- [review.md](review.md) — an independent review record.
- [adr.md](adr.md) — an architecture decision.

Replace bracketed prompts with factual project information. Choose an appropriate profile and review local rules before work. Adapt .gitignore to the stack; ignored files are not automatically protected. Root-anchored output/runtime patterns avoid hiding nested source directories. Inspect `git status --ignored` and `git check-ignore -v -- <path>` before staging. Example environment files must contain placeholders only. Record a file-hash manifest if no Git commit exists. See the [worked example](../examples/synthetic-notes/README.md).
