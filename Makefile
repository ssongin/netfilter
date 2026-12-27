.DEFAULT_GOAL := help

.PHONY: help build shell validate-config requirements ping bootstrap preflight provision deploy upgrade remove backup restore test-static test-unit lint encrypt decrypt

COMPOSE := docker compose
FILE ?= inventory/development/host_vars/home-netfilter/vault.yml
INVENTORY := /workspace/inventory/development/hosts.yml

help: ## Show available commands and descriptions
	@echo Available Netfilter commands:
	@echo   help            Show available commands and descriptions
	@echo   build           Build the pinned Netfilter controller image
	@echo   shell           Open a shell in the Netfilter controller
	@echo   validate-config Validate the selected inventory and configuration
	@echo   requirements    Install pinned Ansible collection requirements
	@echo   ping            Ping all hosts in the selected inventory
	@echo   bootstrap       Bootstrap the dedicated Netfilter account
	@echo   preflight       Run read-only preflight checks
	@echo   provision       Provision selected host infrastructure
	@echo   deploy          Deploy selected applications
	@echo   upgrade         Run the controlled application upgrade workflow
	@echo   remove          Run the ownership-aware application removal workflow
	@echo   backup          Run the manual Restic backup workflow
	@echo   restore         Run the explicit-scope Restic restore workflow
	@echo   test-unit       Run the repository Python unit tests
	@echo   lint            Run ansible-lint in the pinned controller
	@echo   test-static     Syntax-check lifecycle playbooks in the pinned controller
	@echo   encrypt         Encrypt FILE=repository-relative/path (Vault password prompt)
	@echo   decrypt         Decrypt FILE=repository-relative/path (Vault password prompt)

build: ## Build the pinned Netfilter controller image
	$(COMPOSE) build controller

shell: ## Open a shell in the Netfilter controller
	$(COMPOSE) run --rm controller /bin/bash

validate-config: ## Validate the selected inventory and configuration
	$(COMPOSE) run --rm controller python3 /workspace/scripts/validate_inventory.py

requirements: ## Install pinned Ansible collection requirements
	$(COMPOSE) run --rm controller ansible-galaxy collection install -r /workspace/ansible/requirements.yml

ping: ## Ping all hosts in the selected inventory
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible all -i "$(INVENTORY)" -m ping

bootstrap: ## Bootstrap the dedicated Netfilter account
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/bootstrap.yml -e ansible_user=admin --ask-become-pass

preflight: ## Run read-only preflight checks
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/preflight.yml

provision: ## Provision selected host infrastructure
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/provision.yml

deploy: ## Deploy selected applications
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/deploy.yml

upgrade: ## Run the controlled application upgrade workflow
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/upgrade.yml

remove: ## Run the ownership-aware application removal workflow
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/remove.yml

backup: ## Run the manual Restic backup workflow
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/backup.yml

restore: ## Run the explicit-scope Restic restore workflow
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/restore.yml

test-unit: ## Run the repository Python unit tests
	python -m unittest discover -s tests -p 'test_*.py'

lint: ## Run ansible-lint in the pinned controller
	$(COMPOSE) run --rm controller ansible-lint -c /workspace/.ansible-lint /workspace/ansible

test-static: ## Syntax-check lifecycle playbooks in the pinned controller
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/deploy.yml --syntax-check
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/upgrade.yml --syntax-check
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/remove.yml --syntax-check
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/backup.yml --syntax-check
	$(COMPOSE) run --rm -it controller bash /workspace/scripts/ansible-vault-ssh.sh ansible-playbook -i "$(INVENTORY)" /workspace/ansible/restore.yml --syntax-check

encrypt: ## Encrypt the selected inventory and configuration
	$(COMPOSE) run --rm -it controller ansible-vault encrypt "/workspace/$(FILE)" --ask-vault-pass

decrypt: ## Decrypt the selected inventory and configuration
	$(COMPOSE) run --rm -it controller ansible-vault decrypt "/workspace/$(FILE)" --ask-vault-pass