---
applyTo: "docs/**/*.md,planning/**/*.md,mkdocs.yml"
---

# Documentation guidance

- MkDocs Material is the documentation platform.
- Write operational instructions that can be followed by a user unfamiliar with implementation internals.
- Document prerequisites, commands, expected outcomes, rollback/recovery and limitations.
- Distinguish tested platforms from intended but unverified platforms.
- Mark example hostnames, addresses, subnets and credentials as illustrative.
- Never include real secrets, private keys or Vault passwords.
- Keep architecture decisions in `planning/DECISIONS.md`; keep user procedures in `docs/`.
- Do not document future features as if they exist.
- Reuse the `gha-docs` publishing workflow rather than implementing a duplicate docs publisher.
