---
applyTo: "**/*test*,**/molecule/**,.github/workflows/**"
---

# Testing guidance

- Follow `planning/TESTING_STRATEGY.md`.
- Start with YAML/schema validation, Ansible syntax, ansible-lint and documentation build.
- Use Molecule for role tests where practical.
- Use containers for Ansible logic, not as proof of full systemd, kernel, firewall, networking, reboot or hardware behavior.
- Add VM and physical-device tests for behavior containers cannot validate.
- Test idempotency, failure handling, dependency skips, data preservation, secret handling and restore safety.
- Clearly label test environment, distribution, architecture and limitations.
- GitHub-hosted runners only; do not introduce a self-hosted runner.
- Reuse `gha-ansible` where its existing interface supports the required check.
