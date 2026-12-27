# Netfilter

Netfilter is a central Ansible controller for managing explicit application selections on standalone Linux hosts.

Implementation starts with M1: the pinned Docker Compose controller, Windows PowerShell interface, YAML inventory, JSON Schema validation and MkDocs skeleton.

## Get started

1. Read [`planning/README.md`](planning/README.md), following the reading order there.
2. Store the `netfilter_ed25518` private-key text in `ansible_private_key` and its passphrase in `ansible_private_key_passphrase` in the encrypted host `vault.yml`. Add and verify the target host key in the repository `known_hosts` file; the file is currently empty and must be populated before SSH host-key verification can succeed.
3. On Windows without Make, run:
   ```powershell
   .\scripts\netfilter.ps1 build
   .\scripts\netfilter.ps1 validate-config
   .\scripts\netfilter.ps1 requirements
   ```
   Run `.\scripts\netfilter.ps1 help` for all commands.

Commands that read the inventory load the Vault-backed SSH key and passphrase (for example, `.\scripts\netfilter.ps1 ping` and `.\scripts\netfilter.ps1 deploy`). The controller prompts once for the Ansible Vault password and loads the key into a temporary SSH agent; the key and passphrase are not stored in Compose or the repository plaintext. The Vault password cannot be recovered from `vault.yml`.

M1 does not implement target bootstrap or application deployment. The planning documents remain the source of truth for later milestones.

## Repository areas

- `planning/`: vision, architecture, decisions, MVP scope, roadmap, implementation and testing plans, security requirements.
- `ansible/`: controller configuration and pinned collection requirements.
- `inventory/`: YAML inventory examples.
- `schemas/` and `scripts/`: structural inventory validation.
- `docs/` and `mkdocs.yml`: user documentation.
