# Project Vision

## Purpose

Netfilter is a hardware- and distribution-independent Ansible project for preparing and managing standalone Linux infrastructure hosts. A central controller manages remote machines over SSH; managed hosts do not need Git or Ansible installed.

Netfilter aims to make small Linux servers reproducible, maintainable and safer to operate without requiring a Kubernetes cluster or a central secrets platform.

## Operating model

- A controller runs in Docker Compose on the operator's workstation.
- The controller connects to managed hosts over SSH.
- The controller transfers configuration and deployment artifacts to targets; targets do not clone the Netfilter repository.
- Hosts are described through YAML inventories and variables.
- Applications are explicitly selected per host.
- Provisioning, application deployment, upgrades, removal and backup/restore are deliberate operations.

## Design principles

1. **Explicit over implicit**: do not install applications merely because a host belongs to a functional group.
2. **Safe by default**: preserve user data, avoid destructive storage changes, and do not expose administration interfaces publicly by default.
3. **Idempotent operations**: routine deployment should be safe to repeat.
4. **Separation of concerns**: shared host infrastructure belongs to infrastructure roles; application roles declare requirements and manage application-specific resources.
5. **Portable**: support the agreed Debian-family targets and both AMD64 and ARM64, while clearly reporting what has actually been tested.
6. **Independent operation**: do not require Kubernetes, OpenBao, Git, or Ansible on managed hosts.
7. **Documented behavior**: operational procedures and limitations are first-class deliverables.
8. **Controlled evolution**: future capabilities should fit the architecture without being pulled into the MVP prematurely.

## Initial target

The first physical test target is a Libre Computer Le Potato with 2 GB RAM and a 32 GB SD card running Armbian ARM64. It is a test device, not a hard-coded platform assumption.

## Success criteria

The first usable release can connect to a supported remote host, bootstrap and provision it, deploy the three MVP applications, verify their operational state, upgrade and remove them safely, and perform encrypted backup and restore operations. Documentation must explain installation, configuration, operation, limitations and recovery.
