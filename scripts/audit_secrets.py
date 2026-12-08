"""Scan reachable local Git history and working files; never print matched values."""
import argparse
import datetime
import json
import os
from pathlib import Path
import re
import subprocess


RULES = {
    'private-key': rb'-----BEGIN (?:RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----',
    'github-token': rb'\bgh[pousr]_[A-Za-z0-9]{36,255}\b',
    'github-fine-grained-token': rb'\bgithub_pat_[A-Za-z0-9_]{50,255}\b',
    'openai-project-key': rb'\bsk-(?:proj|svcacct)-[A-Za-z0-9_-]{40,}\b',
    'aws-access-key': rb'\b(?:AKIA|ASIA)[A-Z0-9]{16}\b',
}
PATTERNS = {name: re.compile(pattern) for name, pattern in RULES.items()}


def git(root, *args, data=None):
    return subprocess.run(['git', '-C', str(root), *args], input=data,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                          check=True).stdout


def sensitive_path(name):
    p = Path(name)
    return ((p.name == '.env' or p.name.startswith('.env.'))
            and p.name != '.env.example') or p.suffix.lower() in {'.jks', '.keystore'} or name.replace('\\', '/').endswith('android/key.properties')


def inspect(data, path, location, object_id=None):
    findings = []
    if sensitive_path(path):
        findings.append({'rule': 'sensitive-file', 'path': path,
                         'location': location, 'object': object_id})
    if b'\0' in data:
        return findings
    for rule, pattern in PATTERNS.items():
        for match in pattern.finditer(data):
            findings.append({'rule': rule, 'path': path, 'location': location,
                             'object': object_id,
                             'line': data.count(b'\n', 0, match.start()) + 1})
    return findings


def audit(root):
    root = Path(root).resolve()
    entries = git(root, 'rev-list', '--objects', '--all').decode('utf-8', 'replace').splitlines()
    objects = {}
    for entry in entries:
        sha, _, name = entry.partition(' ')
        objects.setdefault(sha, name)
    # Batch prevents one process per historical file. Read canonical blob bytes.
    payload = ''.join(sha + '\n' for sha in objects).encode('ascii')
    raw = git(root, 'cat-file', '--batch', data=payload)
    offset = blobs = 0
    findings = []
    while offset < len(raw):
        end = raw.index(b'\n', offset)
        sha, kind, size = raw[offset:end].split()
        size = int(size)
        offset = end + 1
        data = raw[offset:offset + size]
        offset += size + 1
        if kind == b'blob':
            blobs += 1
            key = sha.decode('ascii')
            findings.extend(inspect(data, objects[key], 'git-history', key))
    paths = git(root, 'ls-files', '--cached', '--others', '--exclude-standard', '-z')
    names = {p.decode('utf-8', 'replace') for p in paths.split(b'\0') if p}
    # Include ignored credential filenames; omit dependency/generated directories.
    excluded = {'.git', '.dart_tool', 'build', 'coverage', 'node_modules', '.idea', '.pub-cache'}
    for directory, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in excluded]
        for name in files:
            relative = (Path(directory) / name).relative_to(root).as_posix()
            if sensitive_path(relative):
                names.add(relative)
    files = 0
    for name in sorted(names):
        p = root / name
        if p.is_file():
            files += 1
            findings.extend(inspect(p.read_bytes(), name, 'working-tree'))
    return {
        'checkedAt': datetime.datetime.now(datetime.timezone.utc).isoformat(),
        'head': git(root, 'rev-parse', 'HEAD').decode().strip(),
        'shallow': git(root, 'rev-parse', '--is-shallow-repository').decode().strip() == 'true',
        'workingTreeDirty': bool(git(root, 'status', '--porcelain')),
        'historicalBlobs': blobs, 'workingFiles': files,
        'ok': not findings, 'findings': findings,
        'scope': 'All blobs reachable from local refs; tracked/unignored working files and ignored credential filenames.',
        'limits': 'Pattern scan, not proof of absence of secrets. Does not inspect unreachable objects, remote refs not fetched, binary content, encrypted archives or unknown credential formats.',
    }


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', default=str(Path(__file__).resolve().parents[1]))
    parser.add_argument('--output', required=True)
    args = parser.parse_args()
    report = audit(args.root)
    target = Path(args.output)
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print(f"Secret audit: {report['historicalBlobs']} historical blobs, {report['workingFiles']} working files; {len(report['findings'])} findings. Values redacted.")
    raise SystemExit(0 if report['ok'] else 1)
