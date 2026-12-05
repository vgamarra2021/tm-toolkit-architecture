#!/usr/bin/env bash
# Reescribe apps/outline/dex/config.yaml desde apps/outline/.env
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
python3 - "$root" << 'PY'
import sys
from pathlib import Path
root = Path(sys.argv[1])
env = {}
for line in (root / "apps/outline/.env").read_text(encoding="utf-8").splitlines():
    line = line.strip()
    if not line or line.startswith("#") or "=" not in line:
        continue
    k, v = line.split("=", 1)
    env[k] = v
secret = env.get("OIDC_CLIENT_SECRET", "missing")
cid = env.get("GITHUB_CLIENT_ID", "")
csec = env.get("GITHUB_CLIENT_SECRET", "")
cfg = f"""issuer: https://docs.telemetriamovil.dev/dex
storage:
  type: sqlite3
  config:
    file: /var/dex/dex.db
web:
  http: 0.0.0.0:5556
oauth2:
  skipApprovalScreen: true
enablePasswordDB: false
staticClients:
  - id: outline
    name: Outline
    secret: {secret}
    redirectURIs:
      - https://docs.telemetriamovil.dev/auth/oidc.callback
connectors:
  - type: github
    id: github
    name: GitHub
    config:
      clientID: "{cid}"
      clientSecret: "{csec}"
      redirectURI: https://docs.telemetriamovil.dev/dex/callback
      orgs: []
"""
out = root / "apps/outline/dex/config.yaml"
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(cfg, encoding="utf-8")
out.chmod(0o644)
print(f"wrote {out}")
PY
