import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class M6QualityTests(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def test_makefile_has_static_and_unit_targets(self):
        makefile = self.read("Makefile")
        self.assertIn("test-static:", makefile)
        self.assertIn("test-unit:", makefile)

    def test_makefile_has_help_for_all_commands(self):
        makefile = self.read("Makefile")
        self.assertIn(".DEFAULT_GOAL := help", makefile)
        self.assertIn("help: ## Show available commands and descriptions", makefile)
        for target in ("build", "shell", "deploy", "upgrade", "remove", "backup", "restore", "lint"):
            self.assertIn(f"{target}: ##", makefile)
        self.assertIn("FILE ?=", makefile)
        self.assertIn("ansible-vault encrypt", makefile)
        self.assertIn("ansible-vault decrypt", makefile)

    def test_m6_documentation_is_in_navigation(self):
        mkdocs = self.read("mkdocs.yml")
        self.assertIn("operations/testing.md", mkdocs)
        self.assertIn("operations/troubleshooting.md", mkdocs)

    def test_platform_status_does_not_claim_hardware(self):
        status = self.read("docs/operations/testing.md")
        self.assertIn("No M4/M5 real-host claim", status)
        self.assertIn("No physical-platform claim", status)
        self.assertIn("No restore success claim", status)

    def test_static_target_covers_lifecycle_playbooks(self):
        makefile = self.read("Makefile")
        for playbook in ("deploy.yml", "upgrade.yml", "remove.yml", "backup.yml", "restore.yml"):
            self.assertIn(playbook, makefile)


if __name__ == "__main__":
    unittest.main()
