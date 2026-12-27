# Implementation Plan

## Delivery rule

Implement the smallest vertical slice that proves the architecture. Do not build future features or speculative abstractions. Update planning documents when a confirmed decision changes.

## M0 — Planning baseline
- Finalize planning documents and Copilot instructions.
- Create repository skeleton and documentation navigation.
- Verify that scope, decisions, architecture and testing strategy agree.
- No Ansible implementation is required in M0.

## M1 — Controller and configuration
- Create Docker Compose controller and pinned Dockerfile dependencies.
- Add Makefile interface and local `.env.example` without secrets.
- Add Ansible configuration and pinned collection requirements.
- Add inventory layout and sample inventory.
- Add dedicated SSH access documentation and bootstrap workflow.
- Add JSON Schemas and schema validation integrated into `gha-ansible` where supported.
- Validate a connection to a disposable Debian/Ubuntu test host.

## M2 — Bootstrap and host provisioning
- Implement bootstrap and read-only preflight.
- Implement minimal common role.
- Implement Docker role only as required by AdGuard.
- Implement minimal central firewall integration safely; preserve unrelated rules and detect conflicts.
- Test idempotency and host compatibility.

## M3 — MVP applications
- Implement AdGuard Home using Docker Compose.
- Implement WireGuard using native packages/systemd and documented manual router configuration.
- Implement Cockpit using native packages and LAN-only exposure.
- Add application metadata/dependencies, config ownership, drift behavior and operational checks.
- Verify independent app failure handling.

## M4 — Lifecycle and safety
- Implement controlled upgrades with pinned versions.
- Implement ownership-aware removal; preserve persistent data by default.
- Add timestamped rollback copies for managed configuration.
- Test repeated deploy, upgrade, partial failure and removal.

## M5 — Backup and restore
- Implement Restic with mandatory repository encryption.
- Implement manual local backup and app-aware consistency handling.
- Implement restore with explicit target/scope confirmation.
- Execute and document a restore test.

## M6 — Quality and first release
- Complete static checks, Molecule coverage and available integration matrix.
- Run physical Libre Potato validation for ARM64/Armbian-specific behavior.
- Finish MkDocs operational guides and troubleshooting.
- Validate GitHub workflows and existing reusable action interfaces.
- Publish first GitHub Release through the agreed automatic release process.

## Implementation constraints

- Do not begin future monitoring/logging/notification features.
- Do not introduce Kubernetes, OpenBao or a remote Git checkout requirement.
- Do not add a generic plugin framework or generalized resource reference counter.
- Do not claim unsupported platforms are tested.
- Prefer a working, understandable implementation over premature abstraction.
