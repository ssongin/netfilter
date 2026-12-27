import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class M3ApplicationTests(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def test_adguard_default_local_dns_rewrites(self):
        defaults = self.read("ansible/roles/applications/adguard/defaults/main.yml")
        tasks = self.read("ansible/roles/applications/adguard/tasks/main.yml")
        self.assertIn("cockpit.netfilter.local", defaults)
        self.assertIn("dns.netfilter.local", defaults)
        self.assertIn("Reconcile default AdGuard DNS rewrites", tasks)

    def test_wg_portal_secret_validation_is_actionable(self):
        tasks = self.read("ansible/roles/applications/wireguard/tasks/main.yml")
        self.assertIn("netfilter_wg_portal_admin_password", tasks)
        self.assertIn("netfilter_wg_portal_session_secret", tasks)
        self.assertIn("netfilter_wg_portal_csrf_secret", tasks)
        self.assertIn("Vault variables", tasks)

    def test_adguard_http_port_does_not_conflict_with_caddy(self):
        adguard_defaults = self.read("ansible/roles/applications/adguard/defaults/main.yml")
        adguard_compose = self.read("ansible/roles/applications/adguard/templates/docker-compose.yml.j2")
        caddy_defaults = self.read("ansible/roles/applications/caddy/defaults/main.yml")
        self.assertIn("netfilter_adguard_host_http_port: 8080", adguard_defaults)
        self.assertIn('{{ netfilter_adguard_host_http_port }}:80/tcp', adguard_compose)
        self.assertIn("netfilter_adguard_host_http_port", caddy_defaults)


if __name__ == "__main__":
    unittest.main()
