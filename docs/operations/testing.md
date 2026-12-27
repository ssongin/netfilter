# Testing and platform status

This matrix distinguishes static/container validation from VM and physical-host validation.

| Area | Environment/status | Claims |
|---|---|---|
| YAML/unit lifecycle checks | Available in this repository; 14 Python tests passed in the current workspace | Static structure and safety assertions only |
| Ansible syntax | Deploy, upgrade, removal, backup and restore playbooks passed syntax checks in the pinned controller | Playbook parsing only |
| Ansible lint | `ansible-lint==26.11.1` passed the repository Ansible tree in the pinned controller | Static lint only; project conventions for namespaced variables and nested application roles are configured |
| MkDocs strict build | Available in the current workspace | Documentation build only |
| Debian 12 ARM64 on Libre Computer AML-S905X-CC, 192.168.1.109 | M3 context recorded in prior sessions; M4/M5 real-host re-test not performed in this run | No M4/M5 real-host claim |
| Libre Computer Le Potato/Armbian ARM64 | Not available in this workspace | No physical-platform claim |
| VM AMD64/ARM64 integration | Not performed | No VM-platform claim |
| Restic restore test | Not performed against a real target | No restore success claim |

Containers do not prove systemd enablement, kernel/WireGuard support, nftables/network behavior, Docker networking, reboot/SSH recovery or hardware behavior.
