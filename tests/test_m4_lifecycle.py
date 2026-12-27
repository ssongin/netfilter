import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class M4LifecycleTests(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def test_repeated_deploy_is_idempotent_structure(self):
        deploy = self.read("ansible/deploy.yml")
        adguard = self.read("ansible/roles/applications/adguard/tasks/main.yml")
        self.assertIn("Reset application deployment failures", deploy)
        self.assertIn("docker_compose_v2:", adguard)
        self.assertIn("Mark AdGuard configuration as Netfilter-owned", adguard)

    def test_upgrade_requires_confirmation_and_pinned_targets(self):
        upgrade = self.read("ansible/upgrade.yml")
        self.assertIn("netfilter_upgrade_confirm", upgrade)
        self.assertIn("@sha256:", upgrade)
        self.assertIn("netfilter_wireguard_upgrade_package_pins", upgrade)
        self.assertIn("netfilter_cockpit_upgrade_package_pins", upgrade)

    def test_partial_failure_is_isolated_and_final_run_fails(self):
        upgrade = self.read("ansible/upgrade.yml")
        deploy = self.read("ansible/deploy.yml")
        self.assertIn("Record AdGuard upgrade failure", upgrade)
        self.assertIn("Record WireGuard upgrade failure", upgrade)
        self.assertIn("Fail run when application upgrade failed", upgrade)
        self.assertIn("rescue:", deploy)
        self.assertIn("Fail run when application deployment failed", deploy)

    def test_removal_requires_confirmation_and_ownership_markers(self):
        removal = self.read("ansible/remove.yml")
        adguard = self.read("ansible/roles/applications/adguard/tasks/remove.yml")
        wireguard = self.read("ansible/roles/applications/wireguard/tasks/remove.yml")
        cockpit = self.read("ansible/roles/applications/cockpit/tasks/remove.yml")
        self.assertIn("netfilter_remove_confirm", removal)
        self.assertIn("netfilter_remove_applications", removal)
        self.assertIn(".netfilter-managed", adguard)
        self.assertIn(".netfilter-managed", wireguard)
        self.assertIn(".netfilter-managed", cockpit)

    def test_managed_config_rollback_is_timestamped_and_bounded(self):
        rollback = self.read("ansible/tasks/managed_config_rollback.yml")
        self.assertIn("iso8601_basic_short", rollback)
        self.assertIn("Remove expired managed configuration rollbacks", rollback)
        self.assertIn("netfilter_rollback_retention", rollback)

    def test_managed_config_rollback_does_not_shadow_its_root_variable(self):
        application_tasks = [
            "ansible/roles/applications/adguard/tasks/main.yml",
            "ansible/roles/applications/cockpit/tasks/main.yml",
            "ansible/roles/applications/wireguard/tasks/main.yml",
        ]
        for relative_path in application_tasks:
            tasks = self.read(relative_path)
            self.assertNotIn("netfilter_rollback_root:", tasks)
            self.assertNotIn("netfilter_rollback_retention:", tasks)


if __name__ == "__main__":
    unittest.main()
