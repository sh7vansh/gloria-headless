## Question

Since we are stripping out VNC and Openbox, we are left with two core background processes:
1. Headless Chromium (running via a start script)
2. `chrome-bridge` MCP server (`antigravity-chrome-bridge mcp --transport streamable-http ...`)

Should we continue to use `supervisord` (like in the original Gloria) to manage both processes in the container, or should we just use a bash script with job control / `wait` to keep it as simple and lightweight as possible?

**Labels**: `wayfinder:grilling`
**Status**: Unclaimed
**Blocked by**: None

## Resolution
We will use a bash script with job control and `wait` to supervise the processes, prioritizing a minimalist setup with fewer dependencies over `supervisord`.
**Status**: Closed
