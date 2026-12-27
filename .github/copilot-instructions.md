# Copilot Instructions — Netfilter

## First read
Before making changes, read:
- `planning/README.md`
- `planning/PROJECT_VISION.md`
- `planning/MVP_SCOPE.md`
- `planning/ARCHITECTURE.md`
- `planning/DECISIONS.md`
- `planning/IMPLEMENTATION_PLAN.md`
- Relevant testing/security/roadmap documents.

These documents are the source of truth. Do not silently change confirmed decisions or expand MVP scope.

## Project constraints
- Netfilter is a central Ansible controller managing remote Linux hosts over SSH.
- Managed hosts do not need Git or Ansible installed.
- Controller runs through Docker Compose.
- Do not require Kubernetes, OpenBao or a remote Git checkout on managed hosts.
- Applications are explicitly selected per host.
- MVP apps are AdGuard Home, WireGuard and Cockpit.
- Monitoring, centralized logging, metrics, notifications, Uptime Kuma and Homepage are not MVP.
- Use YAML inventory and Ansible Vault.
- Preserve SSH host-key verification.
- Never commit plaintext secrets, private keys or Vault passwords.
- Do not use floating `latest` versions.
- Do not expose administration interfaces publicly by default.
- Do not format/repartition storage implicitly.
- Preserve user data and pre-existing/user-managed resources.
- Removal preserves persistent data by default.
- Do not add features from `ROADMAP.md` or `FUTURE_FEATURES.md` unless explicitly requested.

## Implementation behavior
- Prefer Ansible built-ins; use only pinned, necessary collections.
- Keep infrastructure roles responsible for shared host resources.
- Application roles declare dependencies and own app-specific resources.
- Provision required shared infrastructure; do not silently install unselected application dependencies.
- Make deployment idempotent.
- Validate inputs before changing hosts.
- Continue independent application/host work after isolated failures and report a useful final summary.
- Make destructive operations explicit and guarded.
- Use `no_log: true` for secret-bearing tasks.
- Support check/diff where safe and document limitations.
- Add tests for behavior and failure paths.
- Do not claim a platform combination is tested unless it has actually been tested.

## Decision discipline
If a requirement is ambiguous, choose the smallest safe implementation consistent with the documents. If a conflict, security concern or missing architectural decision blocks implementation:
1. Stop the affected change.
2. Explain the conflict and impact.
3. Propose the smallest decision needed.
4. Update planning documents only after the decision is approved.

Do not invent new architecture, generalized frameworks, abstractions or future features to solve an MVP-sized problem.

## Documentation
Update user-facing MkDocs documentation when behavior changes. Update planning/decision documents when an approved architectural decision changes. Keep examples clearly marked as examples and never present illustrative IPs as universal defaults.
