## Destination

A minimal, headless Docker container based on `debian:bookworm-slim` running Chrome for Testing and `chrome-bridge`, exposing an MCP endpoint without any VNC or GUI.

## Notes

- Domain: Docker, Headless Chromium, MCP, Python (`uv`)
- Notes from User: 
  - `mcp-proxy` is NOT needed; `chrome-bridge` has FastMCP built-in. Use `antigravity-chrome-bridge mcp --transport streamable-http --stateless --host 0.0.0.0 --port 8787`.
  - Extension installation and Native Messaging setup should mirror the original Gloria project.
  - The project will be built on GitHub Actions, similarly to Gloria (so multi-arch `amd64`/`arm64` support is expected).

## Decisions so far

- [1-process-supervisor.md](tickets/1-process-supervisor.md) — We will use a minimalist bash script with job control / `wait` to supervise the Chromium and Chrome Bridge processes, skipping `supervisord`.
- [2-base-image.md](tickets/2-base-image.md) — Created `Dockerfile` with `debian:bookworm-slim`, core headless Chromium dependencies, `uv`, and `gloria` user setup.
- [3-install-chrome-bridge.md](tickets/3-install-chrome-bridge.md) — Layered Chrome for Testing, uBlock Origin Lite, and `antigravity-chrome-bridge` (via `uv`) into the Dockerfile.
- [4-entrypoint-script.md](tickets/4-entrypoint-script.md) — Authored `entrypoint.sh` for unprivileged setup of Chrome Bridge, backgrounding Chromium and the MCP server, and terminating if either crashes.
- [5-healthcheck-compose.md](tickets/5-healthcheck-compose.md) — Defined `compose.yaml` with the data volume and exposed port 8787, and added a Chromium healthcheck to the `Dockerfile`.

## Not yet specified

*(The fog is clear)*

## Out of scope

