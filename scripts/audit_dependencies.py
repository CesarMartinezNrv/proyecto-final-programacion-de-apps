"""Record pub.dev package existence, published versions and advisory responses."""
import concurrent.futures
import datetime
import json
from pathlib import Path
import urllib.request

root = Path(__file__).resolve().parent.parent
packages = {}
name = None
for line in (root / 'pubspec.lock').read_text(encoding='utf-8').splitlines():
    if line.startswith('  ') and not line.startswith('   ') and line.endswith(':'):
        name = line.strip()[:-1]
    elif name and line.strip().startswith('version:'):
        packages[name] = line.split('version:', 1)[1].strip().strip('"')
    elif name and line.strip() == 'source: sdk':
        name = None

def fetch(url):
    with urllib.request.urlopen(url, timeout=25) as response:
        return json.load(response)

def audit(entry):
    name, version = entry
    url = f'https://pub.dev/api/packages/{name}'
    try:
        metadata = fetch(f'{url}/versions/{version}')
        advisories = fetch(f'{url}/advisories')
        return {'name': name, 'version': version, 'exists': metadata.get('version') == version,
                'published': metadata.get('published'), 'package_url': f'https://pub.dev/packages/{name}',
                'advisories_url': f'{url}/advisories', 'advisories': advisories}
    except Exception as error:
        return {'name': name, 'version': version, 'error': str(error)}

with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
    results = list(pool.map(audit, sorted(packages.items())))
output = root / 'evidencias/dependencias_cierre.json'
output.write_text(json.dumps({'checked_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
    'scope': 'Versions in lockfile; raw advisories, not an exhaustive security audit.',
    'packages': results}, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
print(f'{len(results)} packages; {sum("error" in p for p in results)} lookup errors. {output}')
for p in results:
    if 'error' in p or p.get('advisories', {}).get('advisories'):
        print(json.dumps(p, ensure_ascii=False))
