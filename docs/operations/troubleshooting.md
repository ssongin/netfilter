# Operational troubleshooting

## SSH host-key or SSH access failure

Confirm `NETFILTER_SSH_DIR` contains the dedicated private key and `known_hosts`, and that the mount remains read-only. SSH host-key checking must remain enabled. Do not disable host-key verification as a workaround.

## Application failure

Deployment and upgrade workflows isolate selected application failures and report them in the overall result. Inspect the application task output, correct the dependency/configuration, and rerun only after the failure is understood. M3/M4 do not provide automatic rollback.

## Firewall conflict

The firewall role refuses active `firewalld` or `ufw` services. Integrate existing firewall management explicitly and review the dedicated Netfilter nftables table before provisioning. Do not assume an existing ruleset is preserved unless it was validated on the target.

## Cockpit or AdGuard exposure

Administration interfaces should remain LAN-only. Verify target firewall policy and interface/subnet assumptions. Example inventory addresses and CIDRs are illustrative.

## Backup or restore failure

Confirm the Restic repository password is available separately and not stored in `.env` or Compose. Check target Restic availability and repository permissions. Restore requires both confirmations and explicit application scope. A staging restore or local copy is not proof of end-to-end recovery until application data and services are verified on the target.

## No real-host confirmation

Syntax checks, Python tests and documentation builds do not validate systemd, package availability, kernel modules, firewall/network behavior, reboot or physical hardware. Report the available test environment explicitly.
