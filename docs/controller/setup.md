# Controller setup

## Primitives

The operator runs Ansible in the pinned Docker Compose controller. Managed hosts do not need Git or Ansible installed.

## Prerequisites

- Docker Engine and Docker Compose
- A dedicated Netfilter SSH private key and matching public key in encrypted host Vault variables
- A repository `known_hosts` file containing verified managed-host keys
- A Vault password (Vault workflows are not enabled in M1)

## Configure a local environment

The Docker Compose controller uses fixed repository paths. `.env` is not required for SSH or Vault access. Vault passwords must be entered interactively.

## Build and validate

```sh
make build
make validate-config
```

SSH host-key verification is enabled and uses `/workspace/known_hosts`.

The sample inventory uses `192.0.2.10` and `example-host`; both are illustrative and must be replaced with a managed host.

## M2 SSH bootstrap

Store the dedicated private key, passphrase and matching public key in the encrypted host `vault.yml` as `ansible_private_key`, `ansible_private_key_passphrase`, and `ansible_public_key`. Set the initial administrative account in the inventory as `admin`; `ansible_user` remains `netfilter` for normal operations after bootstrap.

The bootstrap target must be reachable as the administrative account and have sudo available. From the controller:

```sh
make bootstrap
make preflight
make provision
```

The bootstrap command supplies `ansible_user=admin` and asks for the administrator's sudo password. It creates the `netfilter` account, installs `ansible_public_key`, and configures passwordless sudo. Subsequent preflight/provision operations use the inventory's `netfilter` account.

Do not commit the private key or put secrets in `.env`.

## M2 Docker and firewall behavior

Docker is provisioned only when `adguard` is selected for a host. The role uses live Docker repository pins for supported Debian/Ubuntu codenames; Armbian hosts require explicit `netfilter_docker_distribution` and `netfilter_docker_codename` inventory overrides compatible with the pinned repository mapping.

The firewall role refuses active `firewalld` or `ufw` managers. It installs nftables and creates a dedicated `inet netfilter` table with an accept-policy input chain. The table is Netfilter-owned; application rules are added in later milestones. Persisted configuration appends an include to `/etc/nftables.conf`; review existing nftables configuration before provisioning. M2 has not been validated against real host systemd, nftables, Docker or hardware behavior.
