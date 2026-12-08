"""Behavior checks using disposable Git repositories, with synthetic markers."""
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from audit_secrets import audit, inspect


class AuditTests(unittest.TestCase):
    def test_reports_location_without_value(self):
        marker = ('ghp_' + 'a' * 36).encode()
        result = inspect(b'header\n' + marker, 'example.txt', 'fixture')
        self.assertEqual(result[0]['line'], 2)
        self.assertNotIn(marker.decode(), json.dumps(result))

    def test_environment_example_is_allowed(self):
        self.assertEqual(inspect(b'NO_KEY_REQUIRED=', '.env.example', 'fixture'), [])
        self.assertEqual(inspect(b'', '.env', 'fixture')[0]['rule'], 'sensitive-file')

    def test_finds_removed_historical_value_and_ignored_env(self):
        with tempfile.TemporaryDirectory(prefix='airelibre-audit-') as temporary:
            root = Path(temporary)
            def run(*args):
                subprocess.run(['git', '-C', str(root), *args], check=True,
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            run('init')
            run('config', 'user.name', 'Scanner fixture')
            run('config', 'user.email', 'fixture@example.invalid')
            p = root / 'sample.txt'
            p.write_text('ghp_' + 'a' * 36)
            run('add', 'sample.txt')
            run('commit', '-m', 'Synthetic marker fixture')
            p.write_text('Removed synthetic marker')
            (root / '.gitignore').write_text('.env\n')
            run('add', '.')
            run('commit', '-m', 'Remove marker')
            (root / '.env').write_text('EXAMPLE=')
            report = audit(root)
            self.assertFalse(report['ok'])
            self.assertTrue(any(f['location'] == 'git-history' and f['rule'] == 'github-token' for f in report['findings']))
            self.assertTrue(any(f['path'] == '.env' and f['location'] == 'working-tree' for f in report['findings']))


if __name__ == '__main__':
    unittest.main()
