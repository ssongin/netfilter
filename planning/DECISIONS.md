# Architecture Decision Record

This file summarizes confirmed decisions. It is authoritative unless a later, explicitly recorded decision supersedes an entry.

## Project and execution

1. Netfilter is a central Ansible controller managing remote Linux hosts over SSH.
2. Managed hosts do not need Git or Ansible installed.
3. The controller runs in Docker Compose; no direct Windows/WSL Ansible installation is required.
4. No Docker socket mount is required.
5. Dedicated Netfilter SSH key, separate from personal keys; private key outside Git and mounted read-only.
6. SSH host-key verification remains enabled.
7. Bootstrap uses an existing administrator account with sudo, then creates the dedicated `netfilter` account with passwordless sudo.
8. Vault password is separate from SSH keys and entered interactively.
9. Use Makefile as primary interface; direct Docker Compose commands remain available.
10. Pin controller image, Ansible, collections and dependencies.

## Inventory and configuration

11. YAML inventories with group_vars and host_vars.
12. Multiple independent inventories are supported.
13. Groups describe OS, architecture and function; functional groups do not install applications.
14. Applications are explicitly selected per host; no profiles in MVP.
15. Inventory selection is explicit by default, with optional `.env` default; CLI overrides `.env`.
16. `.env` contains no secrets and is not committed.
17. Configuration uses shared conventions and per-app variable namespaces.
18. JSON Schema plus Ansible runtime validation.
19. Shared base schemas composed with global, inventory and per-application schemas.
20. Configuration includes an explicit version field from the beginning. Migration framework is deferred.
21. Ansible Vault stores group- and host-level secrets. Encrypted Vault files may be committed to the public repository; Vault password remains outside Git.
22. Strict validation covers structure and target-dependent compatibility, dependencies and prerequisites.

## Application and infrastructure model

23. MVP applications: AdGuard Home (Compose), wg-portal-managed WireGuard (Docker replacement), Cockpit (native).
24. Uptime Kuma and Homepage are future scope.
25. Infrastructure roles own shared host resources; application roles own app-specific resources.
26. Applications declare dependencies statically; runtime validates actual host state.
27. Required shared infrastructure can be provisioned automatically; dependent applications must be explicitly selected.
28. Small configurable baseline plus dependency-driven infrastructure; do not install every component on every host.
29. Deployment is idempotent; removing an app from selection does not uninstall it.
30. Drift policy per application: `reconcile`, `report`, `ignore`; default `reconcile` for Ansible-owned config.
31. Existing unmanaged app installations are detected and refused by default. Explicit adoption workflow is deferred.
32. Removal is ownership-aware, preserves data by default and leaves pre-existing/user-managed resources untouched.
33. Shared infrastructure is centrally managed and is not removed as an app-removal side effect.
34. App failures do not stop unrelated apps; dependent apps skip if dependency fails; no automatic rollback.
35. Host failures do not stop other hosts; final summary reports results and overall run fails if any host failed.
36. Parallel deployment is configurable.
37. Check/diff mode is best-effort where Ansible modules permit.
38. App versions are pinned defaults, overridable by inventory; no `latest` and no automatic upgrades.

## Security and operations

39. Functional defaults where safe; security-sensitive settings must be explicitly configured/confirmed.
40. No default credentials or public admin interfaces by default.
41. Secret files/configuration use restrictive permissions; secret tasks use `no_log`.
42. Docker services use persistent storage outside containers and restart policies/health checks where supported.
43. Firewall uses a dedicated Netfilter-owned nftables table; preserve unrelated rules and verify firewall-manager interaction.
44. Applications declare firewall requirements; central firewall role manages rules.
45. IPv4 and IPv6 are both supported and exposure validated independently.
46. Storage management is opt-in; never format/repartition implicitly.
47. Host DNS and Chrony integration are optional and leave existing settings untouched by default.
48. No automatic reboot by default; no OS updates during deploy/provision.
49. Journald retention and Docker log rotation have safe limits.
50. MVP operational checks are not a continuous monitoring platform.

## Backup and recovery

51. Restic is the backup engine.
52. Backup repository encryption is mandatory; repository password stored separately.
53. Manual local backup/restore is MVP; scheduled and remote destinations are future.
54. Prefer app-aware/online-consistent backup methods; stop services only when needed and restore them even after failure.
55. Restore requires explicit target and scope confirmation; never overwrite existing state silently.

## Documentation, CI and release

56. MkDocs Material is first-class.
57. Reuse `gha-docs`, `gha-ansible`, `gha-commit`; avoid duplicating their functionality.
58. GitHub Actions only; no self-hosted runner.
59. GitHub Releases only; no Ansible Galaxy publishing.
60. Automatic semantic releases use existing `gha-commit` behavior on qualifying Conventional Commits merged to `main`.
61. Pin reusable actions to tags or SHAs.

## Testing and support

62. Intended initial distributions: Debian, Ubuntu and Armbian.
63. Intended architectures: AMD64 and ARM64.
64. Test incrementally and label tested vs intended/untested combinations honestly.
65. Containers do not fully validate systemd, kernel modules, firewall/network behavior, reboot or physical hardware.

## Explicitly deferred

66. Continuous monitoring, centralized logging, metrics, forwarding, alerting and notifications are not MVP.
67. No Node Exporter, VictoriaMetrics, Prometheus agents, Grafana, Vector, Fluent Bit or monitoring server in MVP.
68. Application adoption workflow, wizard, automated schema migration framework, remote backup and scheduled backup are future scope.
69. Rocky Linux/Fedora and 32-bit ARM are future support targets.

## WireGuard forwarding

70. WireGuard deployment enables persistent IPv4 forwarding and manages persistent iptables-nft forwarding/MASQUERADE rules for the selected WireGuard CIDR.
71. The default outbound interface is detected from the target's default IPv4 route; `netfilter_wireguard_out_interface` can override it.
72. M3 uses simple MASQUERADE for the WireGuard CIDR so LAN access works without a static route. LAN servers see the target host's LAN address.
73. IPv6 forwarding/NAT and a static-route/NAT-exclusion topology are deferred.
