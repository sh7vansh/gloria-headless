## Question

We need to add the installation steps for Chrome for Testing, uBlock Origin Lite, and the `chrome-bridge` package to the Dockerfile.
We should mimic the multi-arch `amd64`/`arm64` fetching logic from the original Gloria Dockerfile to support GitHub Actions builds.
And use `uv` to install `antigravity-chrome-bridge`.

Write these additions to the Dockerfile.

**Labels**: `wayfinder:task`
**Status**: Unclaimed
**Blocked by**: None

## Resolution
Added steps to the `Dockerfile` to dynamically fetch the correct multi-arch version of Chrome for Testing, download and patch uBlock Origin Lite, and use `uv` to install `antigravity-chrome-bridge`. I also wired up the `entrypoint.sh` structure.
**Status**: Closed
