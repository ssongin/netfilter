import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class M5BackupRestoreTests(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def test_backup_uses_restic_and_encrypted_repository_password(self):
        backup = self.read("ansible/backup.yml")
        self.assertIn("name: restic", backup)
        self.assertIn("restic-password", backup)
        self.assertIn("init", backup)
        self.assertIn("--tag", backup)

    def test_adguard_backup_attempt_restores_service(self):
        backup = self.read("ansible/backup.yml")
        self.assertIn("Stop AdGuard for a consistent backup", backup)
        self.assertIn("Restart AdGuard after backup", backup)

    def test_backup_failures_are_isolated(self):
        backup = self.read("ansible/backup.yml")
        self.assertIn("Record AdGuard backup failure", backup)
        self.assertIn("Record WireGuard backup failure", backup)
        self.assertIn("Record Cockpit backup failure", backup)

    def test_restore_requires_two_confirmations_and_explicit_scope(self):
        restore = self.read("ansible/restore.yml")
        self.assertIn("netfilter_restore_confirm", restore)
        self.assertIn("netfilter_restore_overwrite_confirm", restore)
        self.assertIn("netfilter_restore_applications", restore)

    def test_restore_uses_staging_before_copy(self):
        restore = self.read("ansible/restore.yml")
        self.assertIn("Restore latest snapshot to staging", restore)
        self.assertIn("cp -a", restore)


if __name__ == "__main__":
    unittest.main()
