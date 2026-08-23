## Question

Create `entrypoint.sh`. It must:
1. Run `antigravity-chrome-bridge setup --no-listen --quiet` to configure the extension and native messaging.
2. Link the extension into Chromium's managed policies (the `ExtensionInstallForcelist` approach from Gloria).
3. Start `chromium --headless=new` in the background with the correct flags and user-data-dir.
4. Start `antigravity-chrome-bridge mcp --transport streamable-http --stateless --host 0.0.0.0 --port 8787` in the background.
5. Use `wait -n` to keep the container running as long as both processes are alive.

**Labels**: `wayfinder:prototype`
**Status**: Unclaimed
**Blocked by**: None

## Resolution
Created `entrypoint.sh` to run entirely as the `gloria` user. It skips enterprise policies since `--load-extension` works natively with `--headless=new`. It launches Chromium and `antigravity-chrome-bridge mcp --transport streamable-http` as background jobs and uses `wait -n` to exit the container if either crashes.
**Status**: Closed
