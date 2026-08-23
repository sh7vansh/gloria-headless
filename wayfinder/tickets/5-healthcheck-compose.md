## Question

Define a `compose.yaml` file (or just update the Dockerfile's `HEALTHCHECK`) that models how this container should be run in practice.
1. Healthcheck: Should we use `curl` to ping the streamable-http MCP endpoint, or check if Chromium is responding on port 9222?
2. Persistence: Expose the `/data` volume so the `chromium/profile` and `downloads` folders persist across restarts.

Write the final `compose.yaml` (or update `Dockerfile`) and we are done.

**Labels**: `wayfinder:prototype`
**Status**: Unclaimed
**Blocked by**: None

## Resolution
Created `compose.yaml` with the `gloria-headless-data` volume for persistence, exposed the MCP port `8787`, and added a simple `curl` `HEALTHCHECK` for Chromium's debugging port `9222` to the `Dockerfile`.
**Status**: Closed
