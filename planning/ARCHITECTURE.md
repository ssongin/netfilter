# Architecture

## System overview

Netfilter is a central Ansible controller with remote Linux targets.

```text
Operator workstation
└── Docker Compose
    └── Netfilter Ansible controller
        ├── YAML inventory and variables
        ├── Ansible Vault
        └── SSH (verified host keys)
             ├── Linux host A
             ├── Linux host B
             └── Linux host C
```

Managed hosts require SSH access and the target-side software needed by selected services. They do not require Git or Ansible. Netfilter copies required files and configuration to the host.

## Controller

- Containerized; do not install Ansible directly on Windows/WSL as a project prerequisite.
- Docker Compose is the operator entry point.
- Use a pinned Python slim image, pinned Ansible Core, pinned collections and pinned Python dependencies. Pin the base image by version and digest.
- Install OpenSSH client and required Ansible collections.
- `community.docker` is required for Compose management.
- Prefer Ansible built-ins and keep external collection dependencies minimal.
- No Docker socket mount is required; remote Docker operations happen over SSH through Ansible modules/commands on the target.
- Use a Makefile as the primary convenience interface; direct Compose commands remain available.
- Mount project workspace, dedicated SSH key and known_hosts read-only where appropriate.
- Configure `ANSIBLE_CONFIG` to the repository's `ansible/ansible.cfg`.

## SSH and bootstrap

- Use a dedicated Netfilter SSH key pair, not the operator's personal key.
- Keep the private key outside Git and mount it read-only.
- Verify host keys; do not disable SSH host-key checking as a convenience.
- Initial bootstrap uses an existing administrator account with sudo.
- Bootstrap creates a dedicated `netfilter` user, installs the public key and configures passwordless sudo.
- Subsequent operations use the `netfilter` account.
- Vault password is entered interactively with `--ask-vault-pass`; it is not stored in `.env`, Compose, or the repository.
- SSH key-only authentication is preferred; `sshpass` is not required.

## Inventory and configuration

- YAML inventory with `group_vars` and `host_vars`.
- Support multiple independent inventories.
- Groups may describe OS, architecture or functional purpose. Functional groups do not imply application installation.
- Applications are explicitly listed per host, for example:

```yaml
netfilter_config_version: 1
netfilter_applications:
  - adguard
  - wireguard
  - cockpit
```

- Shared variables use common conventions; application settings use namespaced variables such as `netfilter_adguard_*`.
- Role defaults provide tested application versions; inventory/group/host values may override.
- Do not use floating `latest` tags or automatic upgrades.
- `.env` may provide non-secret local defaults such as inventory selection. CLI arguments override `.env`. `.env` is local and must not contain secrets or be committed.
- Inventory/target selection should be explicit by default. A configured `.env` default is convenience, not hidden targeting.
- Destructive operations require explicit target selection and confirmation.

## Validation

Two layers:
1. JSON Schema validates structure, types, required values, formats, enums and ranges before execution and in CI.
2. Ansible runtime assertions validate target-dependent facts such as OS/architecture compatibility, dependencies, conflicts, ports, available storage, system capabilities and current service state.

Schema organization uses shared definitions composed into global, inventory and per-application schemas. Configuration is versioned from the beginning. A migration framework is not MVP scope.

## Roles and responsibilities

- Infrastructure roles own shared host resources.
- Application roles own application-specific runtime and Ansible-managed configuration.
- Applications declare infrastructure and application dependencies statically.
- Runtime checks validate the actual host state.
- Required shared infrastructure may be provisioned automatically.
- Application dependencies must be explicitly selected by the operator.
- Do not build a generic resource reference-counting engine for MVP.

Proposed roles:
- `common`
- `docker`
- `firewall`
- `security`
- `storage`
- `backup`
- `applications/adguard`
- `applications/wireguard`
- `applications/cockpit`

Only implement roles required by the MVP. A role directory is not a requirement to build a fully featured subsystem.

## Application deployment methods

| Application | Method | Key notes |
|---|---|---|
| AdGuard Home | Docker Compose | Persistent data outside container; pinned image; published ports explicit |
| WireGuard | wg-portal in Docker with host networking | Portal owns local-interface peer/UI management; persistent data/config remain on the host; LAN-only administration |
| Cockpit | Native packages/systemd | Admin UI restricted to LAN by default |

Docker Engine and Compose are provisioned when required. Docker starts at boot; Compose services use restart policies and health checks where supported. Persistent data is outside ephemeral containers.

## Filesystem layout on managed hosts

- `/opt/netfilter`: Compose files and deployment definitions.
- `/etc/netfilter`: Netfilter-managed configuration and environment files.
- `/var/lib/netfilter`: persistent application data.
- `/var/backups/netfilter`: local backup storage.

Use application-specific subdirectories beneath these roots. Do not relocate or delete user data implicitly.

## Network and firewall

- Central firewall role manages a dedicated Netfilter-owned nftables table.
- Do not claim ownership of the entire host firewall ruleset.
- Preserve unrelated tables and existing rules.
- Verify interaction with an existing firewall manager before activating Netfilter rules.
- Applications declare structured requirements (protocol, port, source/exposure).
- Central firewall role translates declarations into rules.
- Default Docker networking is bridge with explicit published ports; host networking only when justified and documented.
- Admin interfaces are LAN-only by default; no public admin exposure.
- WireGuard listens on UDP 51820 by default; router port-forwarding and DHCP configuration are manual and documented.
- Support IPv4 and IPv6 consistently; validate IPv6 exposure independently.
- Detect interfaces/subnets where possible, with explicit host overrides. Do not assume the default route interface is the LAN interface.
- WireGuard is native by default. Enable forwarding/NAT only as required by configured topology.
- Example subnets and addresses in documentation are illustrative, never hard-coded project defaults.

## Host baseline and optional capabilities

- Keep baseline small and configurable.
- Provision only shared infrastructure needed by selected apps or explicitly enabled host features.
- Cockpit is an application, not an unconditional baseline component.
- Do not blindly replace SSH, PAM, resolver, firewall or existing security-manager configuration.
- Storage configuration is opt-in; never format or repartition disks implicitly.
- Host DNS integration and Chrony management are optional and leave existing configuration untouched by default.
- No automatic reboot by default. If explicitly enabled, reboot only when required, wait for SSH and verify host/services.

## Lifecycle

- Separate bootstrap, preflight, provisioning, deployment, upgrade, removal, backup and restore operations.
- Removing an app from the selection list does not uninstall it.
- Removal is ownership-aware: remove app runtime and Netfilter-owned app configuration/rules; preserve persistent data by default; preserve user-managed and pre-existing resources.
- Shared infrastructure remains centrally managed; do not remove it as a side effect of app removal.
- Existing unmanaged application installations are not adopted automatically. Detect conflicts and refuse by default. An explicit adoption workflow is future scope.
- Before replacing Ansible-managed config, make timestamped local rollback copies with configurable retention. Restic backups are an additional layer when configured.
- Drift policy per app: `reconcile`, `report`, `ignore`; default `reconcile` for Ansible-owned configuration only.
- App failures do not stop unrelated apps. Dependent apps are skipped after dependency failure. No automatic rollback.
- Host failures do not stop other hosts; report all outcomes and fail overall if any host failed.
- Configurable parallelism through Ansible forks/serial.
- Support check/diff where modules permit; document limitations.

## Backup and restore

- Restic is the backup engine.
- Repository encryption is mandatory. Store the repository password separately from backup data.
- Manual local backup and restore are MVP; remote destinations and scheduling are future capabilities.
- One Restic repository per invocation/destination; run separately for each configured destination.
- Configurable backup groups may include application data/configuration, host configuration and secrets.
- Prefer native application/database backup mechanisms for consistency. Stop services only when no safe online method exists; ensure services restart after failure and verify health.
- Restore requires explicit host, repository and scope confirmation; do not blindly overwrite existing state.

## Observability boundary

MVP includes only operational checks needed for preflight and deployment verification, plus safe local logging retention. It does not include continuous monitoring, metrics collection, centralized logging, log forwarding, alerting or notifications.

Journald storage limits and Docker log rotation are configured to prevent unbounded disk usage. Future observability must be optional and independently configurable for metrics and logs.

## Documentation and automation

- MkDocs Material is first-class.
- Reuse `gha-docs` for publishing/versioned docs/PR previews, `gha-ansible` for Ansible checks and `gha-commit` for commit/release behavior.
- GitHub Actions only; no self-hosted runner.
- GitHub Releases only; no Ansible Galaxy collection publishing.
- Qualifying Conventional Commits merged to `main` trigger automatic semantic versioning/tag/release through the existing `gha-commit` action. Confirm its actual interface during workflow implementation; do not duplicate its version logic.
