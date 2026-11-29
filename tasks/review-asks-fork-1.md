Goal: review PR https://github.com/GarthDB/paseo-asks/pull/1 (fork GarthDB/paseo-asks, base local/stock-paseo, branch fix/asks-mcp-survives-reload): bridge retry/cached tools/list and listener port+token reuse so the asks MCP survives plugin reload.
Bead: none (A798).
In scope: read the diff in the author worktree wks_18180d0652e95d3f (read only), run typecheck and vitest on Node 22 (npx node@22) from a scratch copy.
Out of scope: any change to the repo; anything touching Paseo's daemon.
Constraints: HARD RULE: never reload, restart, disable or write to the MAIN daemon's asks plugin or ~/.paseo/plugin-data/asks; never touch ~/repos/paseo-asks (the live plugin checkout); no git stash; scratch under mktemp, delete only your own.
Stop if: you would need the live daemon to verify; say so instead.
Focus: do the 3 new tests truly fail on the old code (mutation check)? Races in port/token reuse (stale server.json, port taken, token file permissions)? Retry on 401 masking real auth errors? Latency up to 10 s acceptable? Is the claimed root cause supported or speculation (the author admits it is unconfirmed)? Is the PR body's safe live-verification procedure actually safe (separate home, no main daemon)?
Required checks: typecheck, full vitest, mutation check of each new test.
