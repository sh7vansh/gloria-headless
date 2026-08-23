## Question

Write the initial Dockerfile based on `debian:bookworm-slim`. It should:
1. Install core dependencies required for headless Chromium.
2. Install Python and `uv`.
3. Set up a non-root user (e.g., `gloria`).

This will serve as the foundation before we layer in Chrome for Testing and `chrome-bridge`.

**Labels**: `wayfinder:prototype`
**Status**: Unclaimed
**Blocked by**: None

## Resolution
Created `Dockerfile` based on `debian:bookworm-slim`. Installed headless Chromium dependencies (libnss3, libgbm1, libgtk-3-0, etc.), `python3`, and `uv`. Created the `gloria` user and `/data` volume skeleton.
**Status**: Closed
