# Roadmap

This roadmap is directional. Future items are not MVP requirements and must not be implemented merely because they appear here.

## MVP
See [MVP_SCOPE.md](MVP_SCOPE.md) and [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md).

## Post-MVP candidates

### Application coverage
- Uptime Kuma.
- Homepage.
- Additional standalone infrastructure services.

### Observability
- Optional local monitoring.
- Selectable metrics collectors and backends.
- Selectable log collectors and backends.
- Local, remote or combined metrics/log destinations.
- Dedicated observability-server role.
- External monitoring integrations and notification providers.

### Backup and recovery
- Remote NAS destinations, including SFTP-compatible repositories.
- Multiple destinations (each Restic repository handled separately).
- Configurable systemd timers and retention automation.
- More complete automated recovery workflows.

### Platform and host management
- Rocky Linux and Fedora.
- Additional ARM variants if justified.
- Advanced SMART, temperature and filesystem health checks.
- More extensive resource and swap policies.
- Optional resolver and time-service integrations.

### Configuration evolution
- Automated schema migrations when a real breaking change requires them.
- Explicit application adoption workflow.
- More advanced dependency metadata and version constraints.

### User experience
- Separate configuration wizard project consuming Netfilter's YAML/schema model.

## Prioritization rule

Prioritize based on demonstrated operational need, maintainability and testability. Do not add a feature simply because it is technically possible.
