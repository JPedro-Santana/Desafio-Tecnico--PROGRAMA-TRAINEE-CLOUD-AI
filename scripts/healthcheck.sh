#!/bin/sh
set -eu

python - <<'PY'
import json
import urllib.request

with urllib.request.urlopen("http://127.0.0.1:5000/health", timeout=2) as response:
    payload = json.loads(response.read().decode("utf-8"))
    if response.status != 200 or payload.get("status") != "healthy":
        raise SystemExit(1)
PY
