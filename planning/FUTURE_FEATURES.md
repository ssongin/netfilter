# Future Features

All items in this document are intentionally outside the MVP.

## Monitoring and observability
- Continuous host and application monitoring.
- Metrics collectors and backends selectable independently from log collectors/backends.
- Optional local or remote collection.
- Central observability-server role.
- Potential VictoriaMetrics, VictoriaLogs and Grafana deployment.
- External monitoring integrations.
- Notification providers such as Telegram, email and Discord.

MVP boundary: deployment/preflight health checks only. No continuous polling, monitoring agents, metrics backend, centralized log forwarding, alerting or notifications.

## Applications
- Uptime Kuma.
- Homepage.
- Additional apps based on validated use cases.

## Backup and disaster recovery
- Remote NAS repositories.
- Scheduled backups using systemd timers.
- Expanded recovery orchestration and tested disaster-recovery workflows.

## Platform support
- Rocky Linux and Fedora.
- 32-bit ARM or additional architectures if demand and testing justify them.

## Advanced configuration
- Automated schema migration framework.
- Application adoption workflow for existing unmanaged installations.
- More sophisticated dependency constraints and optional dependencies.
- Separate interactive setup wizard project.

## Advanced host management
- SMART/temperature and filesystem health monitoring.
- Advanced CPU/memory/swap policy management.
- More extensive local DNS and time-service integrations.

Future work must preserve the core model: central Ansible controller, SSH-managed hosts, explicit application selection, shared infrastructure ownership, safe defaults and documented behavior.
