#!/usr/bin/env bash
set -e

echo "═══════════════════════════════════════════════════════"
echo "  Gloria Headless — Persistent Chrome Bridge MCP"
echo "═══════════════════════════════════════════════════════"

DATA_DIR="${GLORIA_DATA:-/data}"
PROFILE_DIR="${DATA_DIR}/chromium/profile"
DOWNLOAD_DIR="${DATA_DIR}/downloads"
HOME_DIR="/home/gloria"

mkdir -p "${PROFILE_DIR}" "${DOWNLOAD_DIR}"
ln -sfn "${DOWNLOAD_DIR}" "${HOME_DIR}/Downloads"

echo "[1/4] Running Chrome Bridge setup..."
# Run setup to generate the extension and native messaging configurations
antigravity-chrome-bridge setup --no-listen --quiet 2>/dev/null || true

CB_EXTENSION_DIR="${HOME_DIR}/.chrome-bridge/extension"
if [ ! -d "${CB_EXTENSION_DIR}" ]; then
    UV_TOOL_EXT=$(find /home/gloria/.local/share/uv/tools -name 'extension' -type d 2>/dev/null | head -1)
    if [ -n "${UV_TOOL_EXT}" ] && [ -d "${UV_TOOL_EXT}" ]; then
        mkdir -p "${HOME_DIR}/.chrome-bridge"
        cp -r "${UV_TOOL_EXT}" "${CB_EXTENSION_DIR}"
    fi
fi

echo "[2/4] Verifying Native Messaging..."
# Ensure the native messaging manifest is in the profile dir so Chromium finds it
NMH_DIR="${PROFILE_DIR}/NativeMessagingHosts"
mkdir -p "${NMH_DIR}"

# The setup command creates this in ~/.config/chromium/NativeMessagingHosts by default.
# Copy it to our custom profile dir just to be safe.
SRC_NMH="${HOME_DIR}/.config/chromium/NativeMessagingHosts/com.chrome_bridge.native.json"
if [ -f "${SRC_NMH}" ]; then
    cp "${SRC_NMH}" "${NMH_DIR}/com.chrome_bridge.native.json"
fi

echo "[3/4] Starting Headless Chromium..."
UBLOCK_DIR="/opt/extensions/ublock-origin-lite"

LOAD_EXTENSIONS="${CB_EXTENSION_DIR}"
if [ -d "${UBLOCK_DIR}" ] && [ -f "${UBLOCK_DIR}/manifest.json" ]; then
    LOAD_EXTENSIONS="${LOAD_EXTENSIONS},${UBLOCK_DIR}"
fi

CHROMIUM_FLAGS=(
    --headless=new
    --user-data-dir="${PROFILE_DIR}"
    --load-extension="${LOAD_EXTENSIONS}"
    --disable-extensions-except="${LOAD_EXTENSIONS}"
    --no-first-run
    --no-default-browser-check
    --disable-background-mode
    --disable-gpu-sandbox
    --disable-dev-shm-usage
    --no-sandbox
    --disable-setuid-sandbox
    --window-size=1920,1080
    --download-default-directory="${DOWNLOAD_DIR}"
    --remote-debugging-port=9222
)

BROWSER_BIN="chromium"
if ! command -v "$BROWSER_BIN" >/dev/null 2>&1; then
    if command -v chromium-browser >/dev/null 2>&1; then
        BROWSER_BIN="chromium-browser"
    elif command -v google-chrome >/dev/null 2>&1; then
        BROWSER_BIN="google-chrome"
    elif command -v google-chrome-stable >/dev/null 2>&1; then
        BROWSER_BIN="google-chrome-stable"
    fi
fi

# Start Chromium in background
"$BROWSER_BIN" "${CHROMIUM_FLAGS[@]}" "about:blank" &
CHROMIUM_PID=$!

echo "[4/4] Starting Chrome Bridge MCP Server..."
MCP_PORT="${GLORIA_MCP_PORT:-8787}"

antigravity-chrome-bridge mcp \
    --transport streamable-http \
    --stateless \
    --host 0.0.0.0 \
    --port "${MCP_PORT}" &
MCP_PID=$!

echo "═══════════════════════════════════════════════════════"
echo "  Headless Gloria is running!"
echo "  MCP: http://localhost:${MCP_PORT}/mcp"
echo "═══════════════════════════════════════════════════════"

# Wait for any process to exit. If one crashes, the container should exit.
wait -n

echo "A background process exited. Shutting down."
kill -TERM $CHROMIUM_PID 2>/dev/null || true
kill -TERM $MCP_PID 2>/dev/null || true
wait $CHROMIUM_PID $MCP_PID 2>/dev/null || true
exit 1
