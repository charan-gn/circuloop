#!/usr/bin/env bash
# Build the Flutter listing/chat UI, serve it through Serverpod, and run the
# Python ledger that stores listings and relays them across the mesh.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PORT="${PORT:-8000}"
UI_PORT="${CIRCULOOP_UI_PORT:-8082}"
API_PORT="${SERVERPOD_API_PORT:-8080}"
BUILD_MODE="auto"

for arg in "$@"; do
  case "$arg" in
    --build) BUILD_MODE="force" ;;
    --no-build) BUILD_MODE="never" ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Usage: $0 [--build|--no-build]" >&2
      exit 2
      ;;
  esac
done

for cmd in flutter dart curl; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Required command '$cmd' not found on PATH." >&2
    echo "Install Flutter 3.44.4+ and the Serverpod CLI, then retry." >&2
    exit 1
  fi
done

WEB_ROOT="$ROOT/circuloop_web"
SERVER_DIR="$WEB_ROOT/circuloop_web_server"
FLUTTER_DIR="$WEB_ROOT/circuloop_web_flutter"
WEB_BUILD="$SERVER_DIR/web/app"

needs_build=0
if [[ "$BUILD_MODE" == "force" ]]; then
  needs_build=1
elif [[ "$BUILD_MODE" == "auto" ]]; then
  if [[ ! -f "$WEB_BUILD/main.dart.js" ]]; then
    needs_build=1
  elif find \
    "$FLUTTER_DIR/lib" \
    "$FLUTTER_DIR/assets" \
    "$FLUTTER_DIR/pubspec.yaml" \
    "$WEB_ROOT/circuloop_web_client/lib" \
    -newer "$WEB_BUILD/main.dart.js" -print -quit 2>/dev/null | grep -q .; then
    needs_build=1
  fi
fi

if [[ "$needs_build" -eq 1 ]]; then
  echo "Building Flutter web UI for Serverpod..."
  (cd "$WEB_ROOT" && dart pub get >/dev/null)
  if command -v serverpod >/dev/null 2>&1; then
    (cd "$SERVER_DIR" && serverpod run flutter_build)
  else
    rm -rf "$WEB_BUILD"
    (cd "$FLUTTER_DIR" && flutter build web --base-href / --output "$WEB_BUILD")
  fi
fi

export CIRCULOOP_UI_PORT="$UI_PORT"
export CIRCULOOP_LEDGER_URL="${CIRCULOOP_LEDGER_URL:-http://127.0.0.1:$PORT}"

ledger_pid=""
pod_pid=""
cleanup() {
  trap - EXIT INT TERM
  if [[ -n "$pod_pid" ]]; then
    kill "$pod_pid" 2>/dev/null || true
  fi
  if [[ -n "$ledger_pid" ]]; then
    kill "$ledger_pid" 2>/dev/null || true
  fi
  if [[ -n "$pod_pid" ]]; then
    wait "$pod_pid" 2>/dev/null || true
  fi
  if [[ -n "$ledger_pid" ]]; then
    wait "$ledger_pid" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

PORT="$PORT" "$ROOT/tools/ledger.sh" &
ledger_pid=$!

( cd "$SERVER_DIR" && exec dart run bin/main.dart ) &
pod_pid=$!

ready=0
for _ in $(seq 1 240); do
  if ! kill -0 "$ledger_pid" 2>/dev/null; then
    echo "Ledger exited before becoming ready." >&2
    exit 1
  fi
  if ! kill -0 "$pod_pid" 2>/dev/null; then
    echo "Serverpod exited before becoming ready." >&2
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
  echo "Serverpod UI/API did not become ready on ports $API_PORT/$UI_PORT." >&2
  exit 1
fi

echo
echo "CircuLoop Flutter UI (served by Serverpod): http://localhost:$UI_PORT/"
echo "Serverpod API:                              http://localhost:$API_PORT/"
echo "Ledger API + docs:                          http://localhost:$PORT/  (/docs)"
echo "Press Ctrl-C to stop both servers."
echo

wait "$pod_pid"
