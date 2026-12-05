#!/usr/bin/env python3
from pathlib import Path
import secrets

p = Path("/opt/tm-toolkit/apps/outline/.env")
raw = p.read_text(encoding="utf-8")
out = []
have = set()
for line in raw.splitlines():
    if line.startswith("GOOGLE_"):
        continue
    if "=" in line and not line.strip().startswith("#"):
        have.add(line.split("=", 1)[0])
    out.append(line)

def add(key, value):
    if key not in have:
        out.append(f"{key}={value}")
        have.add(key)

add("GITHUB_CLIENT_ID", "")
add("GITHUB_CLIENT_SECRET", "")
add("OIDC_CLIENT_ID", "outline")
add("OIDC_CLIENT_SECRET", secrets.token_hex(32))
add("OIDC_ISSUER_URL", "https://docs.telemetriamovil.dev/dex")
add("OIDC_DISPLAY_NAME", "GitHub")
add("OIDC_SCOPES", "openid profile email")

p.write_text("\n".join(out) + "\n", encoding="utf-8")
print("patched", p)
