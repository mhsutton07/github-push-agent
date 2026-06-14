#!/usr/bin/env bash
#
# Pre-flight check for the Bambu MCP setup.
# Verifies prerequisites, loads .env, and tests local network reachability
# of the printer's MQTT (8883) and FTPS (990) ports.
# This does NOT start a print — it only validates that everything is in place.
#
set -euo pipefail

cd "$(dirname "$0")"

bold() { printf '\033[1m%s\033[0m\n' "$1"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$1"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$1"; }
err()  { printf '  \033[31m✗\033[0m %s\n' "$1"; }

bold "Bambu MCP setup — pre-flight check"

# --- .env ---
if [[ ! -f .env ]]; then
  err ".env not found. Run: cp .env.example .env && \$EDITOR .env"
  exit 1
fi
# shellcheck disable=SC1091
set -a; source .env; set +a
ok ".env loaded"

# --- required vars ---
missing=0
for v in PRINTER_HOST BAMBU_SERIAL BAMBU_TOKEN BAMBU_MODEL; do
  if [[ -z "${!v:-}" || "${!v}" == "your_access_token" || "${!v}" == "192.168.1.100" || "${!v}" == "01P00A123456789" ]]; then
    err "$v is unset or still the placeholder value"
    missing=1
  else
    ok "$v set"
  fi
done
[[ $missing -eq 0 ]] || { err "Fill in the placeholders in .env, then re-run."; exit 1; }

# --- node ---
if command -v node >/dev/null 2>&1; then
  ok "node $(node -v)"
else
  err "Node.js not found — install Node 18+ (https://nodejs.org)"; exit 1
fi

# --- slicer ---
if [[ "${SLICER_TYPE:-}" == "bambustudio" ]]; then
  if [[ -n "${SLICER_PATH:-}" && -e "${SLICER_PATH}" ]]; then
    ok "BambuStudio found at $SLICER_PATH"
  else
    warn "SLICER_PATH not found ($SLICER_PATH) — slicing tools will fail until fixed (printing pre-sliced .gcode.3mf still works)"
  fi
fi

# --- ffmpeg (optional) ---
if command -v ffmpeg >/dev/null 2>&1; then ok "ffmpeg present (camera snapshots ok)"; else warn "ffmpeg not in PATH — camera snapshots unavailable (printing unaffected)"; fi

# --- network reachability ---
check_port() {
  local host=$1 port=$2 label=$3
  if command -v nc >/dev/null 2>&1; then
    if nc -z -w 4 "$host" "$port" >/dev/null 2>&1; then ok "$label reachable ($host:$port)"; else err "$label NOT reachable ($host:$port) — is this machine on the printer's LAN? Is LAN/Developer mode on?"; fi
  else
    # fallback to bash /dev/tcp
    if timeout 4 bash -c ">/dev/tcp/$host/$port" 2>/dev/null; then ok "$label reachable ($host:$port)"; else err "$label NOT reachable ($host:$port)"; fi
  fi
}
check_port "$PRINTER_HOST" 8883 "MQTT/TLS"
check_port "$PRINTER_HOST" 990  "FTPS"

bold "Done. If ports are reachable, configure your MCP client (see README) and restart it."
