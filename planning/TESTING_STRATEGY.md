# Testing Strategy

## Goals

Test Ansible logic early, then progressively validate real host behavior. Clearly distinguish simulated/container tests from VM and physical hardware tests.

## Layers

### 1. Static validation (first)
- YAML parsing and schema validation.
- `ansible-playbook --syntax-check`.
- `ansible-lint`.
- Inventory and variable validation.
- MkDocs build.
- GitHub workflow validation where practical.

### 2. Role tests
- Molecule tests for reusable roles.
- Start with Debian/Ubuntu containers for logic that does not require full system behavior.
- Test idempotency, handlers, variable validation and failure paths.

### 3. Integration tests
- Debian and Ubuntu.
- AMD64 and ARM64.
- Armbian on actual hardware for platform-specific behavior.
- Validate package availability, systemd services, file permissions, networking and firewall behavior.

### 4. End-to-end and recovery tests
- Controller setup and SSH bootstrap.
- Preflight and provisioning.
- Deploy all MVP applications.
- Repeat deployment and verify idempotency.
- Upgrade and remove.
- Backup and restore.
- Reboot and recovery behavior where supported.

## Important limitations

Containers cannot fully validate:
- systemd behavior and boot enablement;
- kernel modules and WireGuard kernel support;
- nftables rules, routing, NAT and real network paths;
- reboot and SSH reconnection;
- SD-card/storage behavior or hardware-specific issues.

Use VMs for broader system integration and the Libre Computer Le Potato for actual Armbian ARM64 validation. Do not represent a container test as hardware validation.

## Initial sequence

1. Static checks.
2. Debian/Ubuntu container tests.
3. Molecule role tests.
4. AMD64/ARM64 integration in suitable VMs/runners.
5. Physical Armbian ARM64 tests.
6. Full deployment, backup and disaster-recovery tests.

## CI policy

- GitHub-hosted runners only; no self-hosted runner.
- Reuse `gha-ansible` for supported Ansible validation and execution workflows.
- CI can validate code and container behavior, but cannot prove physical Libre Potato compatibility.
- Report unavailable hardware tests clearly rather than silently skipping their significance.
