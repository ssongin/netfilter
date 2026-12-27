# Security Requirements

## Access and controller
- Use a dedicated Netfilter SSH key, separate from personal keys.
- Keep private keys outside Git and mount read-only.
- Keep SSH host-key verification enabled.
- Use a dedicated `netfilter` account with passwordless sudo after bootstrap.
- Bootstrap through an existing administrator account with sudo.
- Do not store SSH private keys or Vault passwords in `.env`, Compose files or Git.
- Enter the Vault password interactively.

## Secrets
- Use Ansible Vault for group- and host-level secrets.
- Encrypted Vault files may be committed; the Vault password must be strong, unique and backed up separately.
- Deploy runtime secrets with restrictive permissions (normally 0600 where appropriate).
- Use `no_log: true` for tasks that could expose secret values.
- Prefer file-based secret handling where supported; environment variables may be exposed through process/container inspection.
- Never create default credentials or silently generate unrecoverable secrets.

## Network exposure
- Administrative interfaces are LAN-only by default.
- Do not expose Cockpit or AdGuard administration publicly by default.
- WireGuard's UDP listener may be reachable from the internet when explicitly configured; router port forwarding remains a documented manual operation.
- Apply firewall policy consistently to IPv4 and IPv6.
- Do not assume IPv6 is protected by IPv4 rules.
- Preserve unrelated firewall rules and verify interaction with existing firewall managers.

## Configuration and host safety
- Do not blindly replace SSH, PAM, resolver, firewall or security-manager configuration.
- Storage operations are opt-in; never format or repartition disks implicitly.
- Preserve user-managed and pre-existing resources.
- Preserve application data by default during removal.
- Require explicit confirmation for destructive removal, restore and recovery operations.
- Automated destructive operations require an explicit confirmation variable; `.env` must not silently authorize them.
- No automatic reboot or OS upgrade during ordinary deploy/provision.

## Runtime hardening
- Configure safe journald retention and Docker log rotation.
- Use pinned container image versions; no floating `latest`.
- Use least privilege and restrictive permissions where practical.
- Validate required ports and existing service conflicts before changing host state.
- Document any operation that cannot be made fully idempotent or safely simulated.

## Backup security
- Restic repository encryption is mandatory.
- Store repository password separately from repository contents.
- Include secrets in backups only when required and protect them with encryption and access controls.
- A local backup on the same SD card is not protection against device or media failure; document this limitation.
