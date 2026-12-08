"""Conserva respuestas originales NASA POWER y procedencia. Solo biblioteca estándar.

Ejecutar desde cualquier carpeta con Python 3. La descarga no usa credenciales.
La aplicación no ejecuta este script; distribuye los assets revisados en Git.
"""
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import urlencode
from urllib.request import urlopen

root = Path(__file__).resolve().parents[1] / "assets" / "nasa"
root.mkdir(parents=True, exist_ok=True)
cities = {
    "quito": (-0.1807, -78.4678),
    "guayaquil": (-2.1894, -79.8891),
    "cuenca": (-2.9006, -79.0045),
}
manifest = {}
downloads = {}
for city, (latitude, longitude) in cities.items():
    url = "https://power.larc.nasa.gov/api/temporal/monthly/point?" + urlencode({
        "parameters": "T2M,PRECTOTCORR,WS2M", "community": "AG",
        "longitude": longitude, "latitude": latitude,
        "start": 2001, "end": 2024, "format": "JSON",
    })
    with urlopen(url, timeout=60) as response:
        raw = response.read(2_000_001)
    if len(raw) > 2_000_000:
        raise ValueError("Respuesta demasiado grande")
    data = json.loads(raw)
    for key, unit in {"T2M": "C", "PRECTOTCORR": "mm/day", "WS2M": "m/s"}.items():
        assert data["parameters"][key]["units"] == unit, (city, key)
        assert len([k for k in data["properties"]["parameter"][key] if not k.endswith("13")]) == 288
    downloads[city] = raw
    manifest[city] = {
        "url": url, "downloadedAt": datetime.now(timezone.utc).isoformat(),
        "sha256": hashlib.sha256(raw).hexdigest(),
        "requestedLatitude": latitude, "requestedLongitude": longitude,
        "apiVersion": data["header"]["api"]["version"],
        "source": "NASA POWER / MERRA-2", "period": "2001-2024",
        "gridCoordinates": data["geometry"]["coordinates"],
    }
    print(city, len(raw), "bytes", manifest[city]["sha256"])

# No se reemplaza ningún recurso hasta haber descargado y comprobado los tres.
for city, raw in downloads.items():
    (root / f"{city}.json").write_bytes(raw)
(root / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
