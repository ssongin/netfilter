param(
    [Parameter(Position=0)]
    [ValidateSet("help", "build", "shell", "validate-config", "requirements", "ping", "bootstrap", "preflight", "provision", "deploy", "upgrade", "remove", "backup", "restore")]
    [string]$Command = "help",

    [Parameter(ValueFromRemainingArguments=$true)]
    [string[]]$Arguments
)

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
Push-Location $repo
try {
    $inventory = "/workspace/inventory/development/hosts.yml"

    switch ($Command) {
        "help" {
            @"
Usage: .\scripts\netfilter.ps1 <command>

build            Build the controller
shell            Open a controller shell
validate-config  Validate inventory/configuration
requirements     Install pinned Ansible collections
ping             Ping hosts (Vault SSH key)
bootstrap        Bootstrap the Netfilter account (Vault SSH key)
preflight        Run preflight (Vault SSH key)
provision        Provision hosts (Vault SSH key)
deploy           Deploy applications (Vault SSH key)
upgrade          Upgrade applications (Vault SSH key)
remove           Remove applications (Vault SSH key)
backup           Run backup (Vault SSH key)
restore          Run restore (Vault SSH key)
"@
        }
        "build" {
            docker compose build controller
        }
        "shell" {
            docker compose run --rm -it controller /bin/bash
        }
        "validate-config" {
            docker compose run --rm controller python3 /workspace/scripts/validate_inventory.py
        }
        "requirements" {
            docker compose run --rm controller ansible-galaxy collection install -r /workspace/ansible/requirements.yml
        }
        "ping" {
            docker compose run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible all -i $inventory -m ping
        }
        "bootstrap" {
            docker compose run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i $inventory /workspace/ansible/bootstrap.yml -e ansible_user=admin --ask-become-pass
        }
        "preflight" {
            docker compose run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i $inventory /workspace/ansible/preflight.yml
        }
        "provision" {
            docker compose run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i $inventory /workspace/ansible/provision.yml
        }
        "deploy" {
            docker compose run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i $inventory /workspace/ansible/deploy.yml
        }
        "upgrade" {
            docker compose run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i $inventory /workspace/ansible/upgrade.yml
        }
        "remove" {
            docker compose run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i $inventory /workspace/ansible/remove.yml
        }
        "backup" {
            docker compose run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i $inventory /workspace/ansible/backup.yml
        }
        "restore" {
            docker compose run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i $inventory /workspace/ansible/restore.yml
        }
    }
}
finally {
    Pop-Location
}
