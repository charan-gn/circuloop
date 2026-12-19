#!/usr/bin/env bash
# Autostart CircuLoop in GitHub Codespaces: ledger + Serverpod + Flutter web UI,
# public forwarded URLs, and a one-tap Android connect link/discovery manifest.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SELF="$ROOT/tools/codespaces.sh"
PORT="${PORT:-8000}"
API_PORT="${SERVERPOD_API_PORT:-8080}"
UI_PORT="${CIRCULOOP_UI_PORT:-8082}"
BUILD_ARGS=()
MODE="run"

for arg in "$@"; do
  case "$arg" in
    --build|--no-build) BUILD_ARGS+=("$arg") ;;
    --detach) MODE="detach" ;;
    --stop) MODE="stop" ;;
    --status) MODE="status" ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Usage: $0 [--detach|--stop|--status] [--build|--no-build]" >&2
      exit 2
      ;;
  esac
done

# Make Flutter / Serverpod installed in common Codespaces locations discoverable.
for dir in \
  "/tmp/opencode/sdks/flutter/bin" \
  "$HOME/flutter/bin" \
  "$HOME/development/flutter/bin" \
  "$HOME/.pub-cache/bin" \
  "$HOME/.local/state/Dart/install/bin"; do
  if [[ -d "$dir" && ":$PATH:" != *":$dir:"* ]]; then
    PATH="$dir:$PATH"
  fi
done
export PATH

PIDFILE="${CIRCULOOP_CODESPACE_PIDFILE:-/tmp/circuloop-codespaces.pid}"
LOG="${CIRCULOOP_CODESPACE_LOG:-/tmp/circuloop-codespaces.log}"

if [[ "$MODE" == "stop" ]]; then
  if [[ -f "$PIDFILE" ]]; then
    pid="$(cat "$PIDFILE" 2>/dev/null || true)"
    if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
      kill -TERM "$pid" 2>/dev/null || true
      for _ in $(seq 1 40); do
        kill -0 "$pid" 2>/dev/null || break
        sleep 0.25
      done
    fi
    rm -f "$PIDFILE"
    echo "Stopped CircuLoop Codespaces stack."
  else
    echo "CircuLoop Codespaces stack is not running."
  fi
  exit 0
fi

if [[ "$MODE" == "status" ]]; then
  if [[ -f "$PIDFILE" ]] && kill -0 "$(cat "$PIDFILE" 2>/dev/null || echo 0)" 2>/dev/null; then
    echo "CircuLoop Codespaces stack is running (pid $(cat "$PIDFILE"))."
    echo "Log: $LOG"
  else
    echo "CircuLoop Codespaces stack is not running."
  fi
  exit 0
fi

if [[ -z "${CODESPACE_NAME:-}" ]]; then
  echo "CODESPACE_NAME is not set; this launcher is for GitHub Codespaces." >&2
  echo "For local development run ./tools/web.sh instead." >&2
  exit 1
fi

DOMAIN="${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
LEDGER_URL="https://${CODESPACE_NAME}-${PORT}.${DOMAIN}"
API_URL="https://${CODESPACE_NAME}-${API_PORT}.${DOMAIN}"
WEB_URL="https://${CODESPACE_NAME}-${UI_PORT}.${DOMAIN}"

if [[ "$MODE" == "detach" ]]; then
  if [[ -f "$PIDFILE" ]] && kill -0 "$(cat "$PIDFILE" 2>/dev/null || echo 0)" 2>/dev/null; then
    echo "CircuLoop Codespaces stack is already starting/running (pid $(cat "$PIDFILE"))."
    exit 0
  fi
  mkdir -p "$(dirname "$PIDFILE")" "$(dirname "$LOG")"
  nohup bash "$SELF" "${BUILD_ARGS[@]}" >"$LOG" 2>&1 &
  echo $! >"$PIDFILE"
  echo "Starting CircuLoop Codespaces stack in the background (pid $(cat "$PIDFILE"))."
  echo "Log: $LOG"
  exit 0
fi

export CIRCULOOP_UI_URL="$WEB_URL/"
export CIRCULOOP_PUBLIC_LEDGER_URL="$LEDGER_URL"
export CIRCULOOP_PUBLIC_API_URL="$API_URL"
export CIRCULOOP_PUBLIC_UI_URL="$WEB_URL/"

web_pid=""
cleanup() {
  trap - EXIT INT TERM
  if [[ -n "$web_pid" ]]; then
    kill -TERM "$web_pid" 2>/dev/null || true
    wait "$web_pid" 2>/dev/null || true
  fi
  rm -f "$PIDFILE"
}
trap cleanup EXIT INT TERM

"$ROOT/tools/web.sh" "${BUILD_ARGS[@]}" &
web_pid=$!

ready=0
for _ in $(seq 1 900); do
  if ! kill -0 "$web_pid" 2>/dev/null; then
    echo "CircuLoop stack exited before becoming ready. See output above." >&2
    exit 1
  fi
  if curl -fsS "http://127.0.0.1:$PORT/health" >/dev/null 2>&1 &&
    curl -fsS "http://127.0.0.1:$UI_PORT/" >/dev/null 2>&1 &&
    curl -sS -o /dev/null "http://127.0.0.1:$API_PORT/" 2>/dev/null; then
    ready=1
    break
  fi
  sleep 0.5
done

if [[ "$ready" -ne 1 ]]; then
  echo "CircuLoop stack did not become ready on ports $PORT/$API_PORT/$UI_PORT." >&2
  exit 1
fi

publish_port() {
  local port="$1"
  if ! command -v gh >/dev/null 2>&1; then
    echo "Warning: gh CLI not found; set port $port to Public in the Ports tab." >&2
    return 0
  fi
  for _ in $(seq 1 30); do
    if GH_PROMPT_DISABLED=1 gh codespace ports visibility "${port}:public" \
      -c "$CODESPACE_NAME" >/dev/null 2>&1; then
      return 0
    fi
    sleep 1
  done
  echo "Warning: could not make port $port public automatically; set it to Public in the Ports tab." >&2
}

publish_port "$PORT"
publish_port "$API_PORT"
publish_port "$UI_PORT"

encoded_ledger="$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=""))' "$LEDGER_URL" 2>/dev/null || printf '%s' "$LEDGER_URL")"

echo
echo "CircuLoop is running in GitHub Codespaces:"
echo "  Flutter web UI:      $WEB_URL/"
echo "  Android ledger:      $LEDGER_URL"
echo "  Serverpod API:       $API_URL"
echo "  Android connect:     $LEDGER_URL/connect"
echo "  Discovery manifest:  $LEDGER_URL/discover"
echo "  Android deep link:   circuloop://connect?ledger=$encoded_ledger"
echo
echo "Android devices on the local network still use UDP 8100 auto-discovery;"
echo "Codespaces has no LAN route from phones, so open the connect link on the"
echo "phone to save the public ledger URL (the app then auto-connects on launch)."
echo

wait "$web_pid"
