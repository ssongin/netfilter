# Inventory configuration

Netfilter uses YAML inventories. Applications are selected explicitly per host:

```yaml
netfilter_config_version: 1
netfilter_applications:
  - adguard
  - wireguard
  - cockpit
```

Functional groups do not imply application installation.

Validate an inventory from the controller:

```sh
make validate-config
```

The example addresses and hostnames are illustrative. Never commit plaintext SSH private keys, Vault passwords or other secrets.

## Vault host variables

Ansible host vars may be split into `vars.yml` and `vault.yml` under `inventory/development/host_vars/<host>/`.
This is a valid layout: Ansible loads the directory for the matching inventory host.

```text
inventory/development/host_vars/home-netfilter/
  vars.yml
  vault.yml
```

Keep non-secret, controller-visible settings in `vars.yml`, and secrets in the encrypted `vault.yml`.
For example, `vars.yml` may set `ansible_host`, `ansible_user`, and `ansible_ssh_private_key_file`.
Initial password bootstrap variables such as `ansible_password` and `ansible_become_password` belong in Vault.
Do not put plaintext Vault passwords or SSH private keys in `.env` or Compose.

Encrypt or decrypt a repository-relative file without mounting the SSH directory:

```sh
make encrypt FILE=inventory/development/host_vars/home-netfilter/vault.yml
make decrypt FILE=inventory/development/host_vars/home-netfilter/vault.yml
```

The Vault password is entered interactively by Ansible Vault.

The Vault PEM route uses `ansible_private_key` for PEM key contents and
`ansible_private_key_passphrase` for the key passphrase. `ansible_ssh_passphrase`
and `ansible_ssh_private_key_file` are not the passphrase/key-content combination
used by this route. Remove `IdentityFile=` and `ansible_ssh_private_key_file`
when relying on Vault PEM contents.
