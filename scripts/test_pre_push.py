"""Exercise the real hook's branch guard, configured runner and failure status."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


@unittest.skipUnless(Path('/bin/sh').is_file(), 'Requires a POSIX shell; runs in CI')
class PrePushTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='airelibre-hook-')
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.hook = Path(__file__).resolve().parents[1] / '.githooks' / 'pre-push'
        self.arguments = self.root / 'arguments.txt'
        runner = self.root / 'PowerShell portable' / 'pwsh'
        runner.parent.mkdir()
        self.executable(runner, 'printf "%s\\n" "$@" > "$HOOK_PROBE_ARGS"\nexit "$HOOK_PROBE_EXIT"\n')
        self.executable(self.root / 'git', 'printf "%s\\n" "$HOOK_PROBE_RUNNER"\n')
        self.env = dict(os.environ, PATH=str(self.root) + os.pathsep + os.defpath,
                        HOOK_PROBE_RUNNER=str(runner), HOOK_PROBE_ARGS=str(self.arguments),
                        HOOK_PROBE_EXIT='0')

    @staticmethod
    def executable(path, body):
        path.write_text('#!/bin/sh\n' + body, encoding='utf-8')
        path.chmod(0o755)

    def run_hook(self, remote='refs/heads/codex/probe'):
        update = f'refs/heads/codex/probe {"1" * 40} {remote} {"0" * 40}\n'
        return subprocess.run(['/bin/sh', str(self.hook)], cwd=self.root,
                              env=self.env, input=update, text=True,
                              capture_output=True, check=False)

    def test_main_is_blocked_before_starting_runner(self):
        result = self.run_hook('refs/heads/main')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('main solo recibe cambios', result.stderr)
        self.assertFalse(self.arguments.exists())

    def test_configured_path_with_spaces_runs_checks_and_preserves_exit_code(self):
        for status in (0, 7):
            with self.subTest(status=status):
                self.env['HOOK_PROBE_EXIT'] = str(status)
                self.assertEqual(self.run_hook().returncode, status)
                self.assertEqual(self.arguments.read_text().splitlines(),
                                 ['-NoProfile', '-File', 'scripts/check.ps1'])

    def test_missing_configured_runner_blocks_push(self):
        self.env['HOOK_PROBE_RUNNER'] = str(self.root / 'missing-pwsh')
        result = self.run_hook()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('airelibre.pwsh', result.stderr)
        self.assertFalse(self.arguments.exists())


if __name__ == '__main__':
    unittest.main()
