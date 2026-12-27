#!/usr/bin/env python3

import os
import sys
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator
from jsonschema.exceptions import SchemaError
from referencing import Registry, Resource


ROOT = Path("/workspace") if Path("/workspace").exists() else Path(__file__).resolve().parents[1]
SCHEMA_DIR = ROOT / "schemas"


def load_yaml(path: Path):
    with path.open("r", encoding="utf-8") as stream:
        return yaml.safe_load(stream)


def inventory_path() -> Path:
    configured = os.environ.get("NETFILTER_INVENTORY")
    if configured:
        path = Path(configured)
        if not path.is_absolute():
            path = ROOT / path
        return path
    return ROOT / "inventory/development/hosts.yml"


def main() -> int:
    schema_path = SCHEMA_DIR / "inventory.schema.json"
    base_schema_path = SCHEMA_DIR / "base.schema.json"
    try:
        schema = load_yaml(schema_path)
        base_schema = load_yaml(base_schema_path)
    except Exception as exc:
        print(f"Unable to load schemas: {exc}", file=sys.stderr)
        return 2

    try:
        Draft202012Validator.check_schema(schema)
    except SchemaError as exc:
        print(f"Invalid inventory schema: {exc.message}", file=sys.stderr)
        return 2

    path = inventory_path()
    if not path.exists():
        print(f"Inventory not found: {path}", file=sys.stderr)
        return 2

    try:
        inventory = load_yaml(path)
    except Exception as exc:
        print(f"Unable to load inventory {path}: {exc}", file=sys.stderr)
        return 2

    registry = Registry().with_resource(
        "https://netfilter.local/schemas/base.schema.json",
        Resource.from_contents(base_schema),
    )
    validator = Draft202012Validator(schema, registry=registry)
    errors = sorted(validator.iter_errors(inventory), key=lambda error: list(error.absolute_path))
    if errors:
        for error in errors:
            location = ".".join(str(part) for part in error.absolute_path) or "<root>"
            print(f"{path}: {location}: {error.message}", file=sys.stderr)
        return 1

    print(f"Inventory validation passed: {path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
