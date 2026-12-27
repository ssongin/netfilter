#!/usr/bin/env bash
set -euo pipefail

inventory=/workspace/inventory/development/hosts.yml
tmp="$(mktemp -d)"
agent_started=false

cleanup() {
    if [ "$agent_started" = true ] && [ -n "${SSH_AGENT_PID:-}" ]; then
        ssh-agent -k >/dev/null 2>&1 || true
    fi
    rm -rf "$tmp"
}
trap cleanup EXIT

printf "Ansible Vault password: " >&2
stty -echo
IFS= read -r vault_password
stty echo
printf "\n" >&2
printf '%s\n' "$vault_password" >"$tmp/vault-password"
chmod 600 "$tmp/vault-password"
unset vault_password

vault_file=/workspace/inventory/development/host_vars/home-netfilter/vault.yml
decrypted_vault="$tmp/vault.yml"
ansible-vault view \
    --vault-password-file "$tmp/vault-password" \
    "$vault_file" >"$decrypted_vault"
chmod 600 "$decrypted_vault"

python3 - "$decrypted_vault" "$tmp" <<'PY'
import pathlib
import sys

import yaml

vault_path = pathlib.Path(sys.argv[1])
tmp = pathlib.Path(sys.argv[2])
vault = yaml.safe_load(vault_path.read_text(encoding="utf-8")) or {}

key = vault.get("ansible_private_key")
passphrase = vault.get("ansible_private_key_passphrase")
if not isinstance(key, str) or len(key) < 100:
    raise SystemExit("Vault ansible_private_key is missing or too short.")
if not isinstance(passphrase, str) or not passphrase:
    raise SystemExit("Vault ansible_private_key_passphrase is missing.")

key_path = tmp / "netfilter_ed25518"
passphrase_path = tmp / "passphrase"
key_path.write_text(key.rstrip() + "\n", encoding="utf-8")
passphrase_path.write_text(passphrase, encoding="utf-8")
key_path.chmod(0o600)
passphrase_path.chmod(0o600)
PY

first_line="$(sed -n '1p' "$tmp/netfilter_ed25518")"
last_line="$(tail -n 1 "$tmp/netfilter_ed25518")"
case "$first_line" in
    "-----BEGIN OPENSSH PRIVATE KEY-----"|"-----BEGIN RSA PRIVATE KEY-----"|"-----BEGIN EC PRIVATE KEY-----"|"-----BEGIN PRIVATE KEY-----")
        echo "Vault SSH key opening boundary: recognized"
        ;;
    *)
        echo "Vault SSH key opening boundary: unrecognized" >&2
        ;;
esac
case "$last_line" in
    "-----END OPENSSH PRIVATE KEY-----"|"-----END RSA PRIVATE KEY-----"|"-----END EC PRIVATE KEY-----"|"-----END PRIVATE KEY-----")
        echo "Vault SSH key closing boundary: recognized"
        ;;
    *)
        echo "Vault SSH key closing boundary: missing or unrecognized" >&2
        ;;
esac

export DISPLAY=:0
export ANSIBLE_SSH_AGENT=auto
"$@" \
    --vault-password-file "$tmp/vault-password" \
    --extra-vars "@$decrypted_vault"

