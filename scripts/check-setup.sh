#!/usr/bin/env bash
set -euo pipefail

echo "=== UniRouter CLI Setup Diagnostics ==="

# 1. Check Claude Code binary
if command -v claude >/dev/null 2>&1; then
  echo "[OK] claude CLI found: $(claude --version 2>/dev/null || echo 'installed')"
else
  echo "[WARN] claude CLI not found in PATH."
  echo "       Install macOS/Linux: curl -fsSL https://claude.ai/install.sh | bash"
fi

# 2. Validate ~/.claude/settings.json if present
SETTINGS_FILE="${HOME}/.claude/settings.json"
if [ -f "${SETTINGS_FILE}" ]; then
  echo "[INFO] Checking ${SETTINGS_FILE}..."
  python3 - "${SETTINGS_FILE}" <<'PY'
import json, sys
path = sys.argv[1]
try:
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)
except Exception as e:
    print(f"[ERR] Invalid JSON in {path}: {e}")
    sys.exit(1)

env = data.get("env", {}) if isinstance(data, dict) else {}
base = str(env.get("ANTHROPIC_BASE_URL", "")).strip()
tok = str(env.get("ANTHROPIC_AUTH_TOKEN", "")).strip()

if not base:
    print("[WARN] ANTHROPIC_BASE_URL is not set.")
elif base.rstrip("/") == "https://unirouter.xyz/v1":
    print("[ERR] Remove trailing /v1 from ANTHROPIC_BASE_URL for Claude Code! Use: https://unirouter.xyz")
elif base.rstrip("/") == "https://unirouter.xyz":
    print("[OK] ANTHROPIC_BASE_URL = https://unirouter.xyz")
else:
    print(f"[INFO] ANTHROPIC_BASE_URL = {base}")

if not tok or "REPLACE_WITH" in tok:
    print("[WARN] ANTHROPIC_AUTH_TOKEN still uses a placeholder or is missing.")
elif tok.startswith("sk-"):
    print("[OK] ANTHROPIC_AUTH_TOKEN format looks valid (sk-...).")
else:
    print("[WARN] ANTHROPIC_AUTH_TOKEN does not start with sk-.")
PY
else
  echo "[INFO] ${SETTINGS_FILE} not created yet. Copy configs/claude-code.settings.json to start."
fi

# 3. Check public pricing endpoint (does NOT hit /v1/messages)
if command -v curl >/dev/null 2>&1; then
  echo "[INFO] Checking https://unirouter.xyz/api/pricing reachability..."
  if curl -fsSL --max-time 8 "https://unirouter.xyz/api/pricing" | python3 -c "
import json, sys
d = json.load(sys.stdin)
ratios = d.get('group_ratio', {})
models = [m.get('model_name') for m in d.get('data', []) if m.get('model_name')]
print('[OK] Gateway reachable. Public group_ratio:', ratios.get('default'), '| Sample models:', ', '.join(models[:4]))
"; then
    true
  else
    echo "[WARN] Could not parse /api/pricing right now (check network/DNS)."
  fi
fi

echo ""
echo "Next step (do NOT test with raw curl /v1/messages, as non-CLI clients return unbilled HTTP 403):"
echo "  1) Run: claude"
echo "  2) Type: /status   (verify Anthropic base URL = https://unirouter.xyz)"
echo "  3) Type: /model claude-sonnet-5-5   (or claude-opus-5-5)"
