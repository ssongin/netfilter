---
applyTo: "ansible/**/*.yml,ansible/**/*.yaml,ansible/**/*.j2"
---

# Ansible implementation guidance

- Use clear, role-oriented Ansible structure and meaningful task names.
- Keep shared host infrastructure in infrastructure roles; keep application-specific behavior in application roles.
- Use namespaced variables (`netfilter_<app>_*`) and role defaults for tested pinned versions.
- Validate required variables, types, allowed values and host compatibility before making changes.
- Use handlers for service restarts when configuration changes.
- Make tasks idempotent and use check-mode-aware behavior where supported.
- Protect secrets with `no_log: true` and restrictive file permissions.
- Never disable SSH host-key verification.
- Do not use `latest` image tags or unpinned dependencies.
- Preserve unrelated firewall tables/rules and existing host configuration.
- Never format/repartition disks implicitly.
- Do not delete persistent application data during ordinary removal.
- Ensure services are restored after backup operations even when a task fails.
- Document modules/tasks that cannot be safely checked or made idempotent.
- Add Molecule coverage for role behavior where practical.
