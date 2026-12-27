# Netfilter Planning

This directory is the planning source of truth for Netfilter. Read these documents before implementing or changing project behavior.

## Reading order

1. [Project vision](PROJECT_VISION.md)
2. [MVP scope](MVP_SCOPE.md)
3. [Architecture](ARCHITECTURE.md)
4. [Decisions](DECISIONS.md)
5. [Implementation plan](IMPLEMENTATION_PLAN.md)
6. [Testing strategy](TESTING_STRATEGY.md)
7. [Security requirements](SECURITY_REQUIREMENTS.md)
8. [Roadmap](ROADMAP.md)
9. [Future features](FUTURE_FEATURES.md)

## Authority and change control

- `DECISIONS.md` records confirmed decisions.
- `MVP_SCOPE.md` defines what belongs in the first usable release.
- `ARCHITECTURE.md` describes the agreed system shape.
- `ROADMAP.md` and `FUTURE_FEATURES.md` describe work explicitly outside the MVP.
- `IMPLEMENTATION_PLAN.md` orders delivery; it does not authorize expanding scope.

If implementation reveals a conflict, missing requirement, or unsafe assumption, stop that part of the work, explain the issue, and propose a documented decision. Do not silently reinterpret confirmed decisions.

## Status labels

- **Confirmed**: an explicit architectural decision.
- **MVP**: required for the first usable release.
- **Future**: intentionally deferred.
- **Implementation choice**: a reasonable technical detail that may be selected by the implementer without changing architecture.
- **Open**: not yet decided; do not invent a project-wide rule.

These documents are the project's current planning baseline. Update them when decisions change.
