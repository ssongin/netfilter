# MVP Scope

## MVP objective

Deliver one complete, documented, repeatable workflow for managing standalone Linux hosts over SSH. Optimize for a reliable first release, not for implementing every planned platform capability.

## Included

### Controller and access
- Docker Compose-based Ansible controller.
- Dedicated Netfilter SSH key, separate from personal keys.
- SSH host-key verification enabled.
- Read-only mount of the dedicated private key and known_hosts.
- Initial bootstrap through an existing administrative SSH account with sudo.
- Create a dedicated `netfilter` account with passwordless sudo and install its public key.
- Vault password entered interactively; never put it in Compose or `.env`.

### Configuration
- YAML inventories, `group_vars`, and `host_vars`.
- Multiple independent inventories, such as production and development.
- Explicit per-host application selection.
- Ansible Vault for group- and host-level secrets.
- Encrypted Vault files may be committed; Vault password remains outside Git.
- JSON Schema structural validation plus essential Ansible runtime assertions.
- A configuration version field from the beginning.

### Host provisioning
- Essential common host preparation.
- Docker Engine and Compose plugin when required by selected applications.
- Centralized firewall management for Netfilter-owned rules.
- Optional host capabilities only when explicitly configured or required.
- Do not format or repartition disks implicitly.
- Do not replace existing firewall/resolver/security configuration blindly.

### Applications
- AdGuard Home: Docker Compose.
- WireGuard: wg-portal Docker replacement for native MVP WireGuard management.
- Cockpit: native packages and systemd.
- Explicit application list per host; no profiles in the MVP.

### Lifecycle
- `bootstrap.yml`
- `preflight.yml`
- `provision.yml`
- `deploy.yml`
- `upgrade.yml`
- `remove.yml`
- `backup.yml`
- `restore.yml`

Additional playbooks such as OS update, recovery, and dedicated uninstall of infrastructure may be added only if needed to deliver the above workflows safely. Do not expand MVP solely to fill a previously proposed file tree.

### Operational behavior
- Deployment is idempotent and safe to rerun.
- Removing an app from the selected list does not uninstall it.
- Removal is a separate explicit operation.
- Removal preserves persistent data by default.
- User-managed and pre-existing resources are preserved.
- Configuration drift policy is configurable per application: `reconcile`, `report`, or `ignore`; default `reconcile` for Ansible-owned configuration.
- Application failures do not stop unrelated applications.
- Failed dependencies cause dependent applications to be skipped.
- Host failures do not stop other hosts; summarize outcomes and fail the overall run if any host failed.
- Parallelism is configurable.
- `--check` and `--diff` are supported where modules permit, with limitations documented.
- Operational verification runs during preflight/deployment; this is not continuous monitoring.

### Backup and restore
- Restic.
- Encrypted repositories; repository password stored separately from backup data, using Vault for deployment secrets.
- Manual backup/restore in the MVP.
- Local destination support first.
- App-aware backup where practical; prefer native application/database backup mechanisms.
- Restore requires explicit target and scope confirmation.
- Do not overwrite an existing installation without clear confirmation and safeguards.

### Security and operations
- Safe baseline and configurable essential hardening.
- Restrictive permissions for secrets and sensitive configuration.
- `no_log: true` for secret-bearing tasks.
- Journald retention limits and Docker log rotation.
- No default credentials.
- No public admin interfaces by default.
- No automatic reboot by default.
- No automatic OS updates during deploy/provision.

### Documentation, CI and release
- MkDocs Material documentation.
- Reuse `gha-docs`, `gha-ansible`, and `gha-commit`; do not duplicate their responsibilities.
- GitHub Actions only; no self-hosted runner.
- GitHub Releases only; no Ansible Galaxy publishing.
- Automatic semantic releases driven by qualifying Conventional Commits merged to `main`, using the existing `gha-commit` behavior.
- Pin reusable actions to tags or SHAs.

## Explicitly out of MVP

- Continuous monitoring, metrics agents/backends, centralized logging, log forwarding, alerting and notifications.
- Node Exporter, VictoriaMetrics, Prometheus agents, Grafana, Vector, Fluent Bit, or an observability server.
- Uptime Kuma and Homepage.
- Automated router/DHCP configuration.
- Automatic application adoption workflow.
- Interactive configuration wizard.
- Rocky Linux and Fedora support.
- Automated schema migration framework.
- Advanced resource orchestration, generalized reference counting, and complex dependency constraints.
- Automatic scheduled backups and remote NAS destinations (architecture should not preclude them).
- Advanced SMART/temperature monitoring.
- 32-bit ARM support.

## Supported platform intent

Intended initial support:
- Distributions: Debian, Ubuntu, Armbian.
- Architectures: AMD64 (`x86_64`) and ARM64 (`aarch64`).

Testing is incremental. Documentation and release notes must distinguish tested combinations from intended but unverified combinations. Containers alone do not prove systemd, kernel module, firewall, network, reboot, or hardware behavior.

## Definition of MVP done

- A clean controller setup works from documented instructions.
- A supported test host can be bootstrapped and provisioned.
- All three MVP applications can be selected and deployed.
- A second deployment is idempotent.
- Preflight and deployment verification produce useful results.
- Upgrade and removal behave according to ownership/data-preservation rules.
- Encrypted backup and a documented restore test succeed.
- Static checks, initial Molecule tests, documentation build and GitHub workflows pass.
- Limitations and untested platform combinations are documented.
