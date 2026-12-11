# CHOSEN.EXE

## Roblox Public Beta Rules
- Language: Strict Luau (`--!strict` where possible).
- Security first: Never trust client arguments in RemoteEvents/RemoteFunctions. Validate types, distance, cooldowns, and ownership on the server.
- Memory & Performance: Always disconnect RBXScriptConnections on player leave or instance destroy. Avoid heavy loops in RunService.Heartbeat without throttling.
- DataStore: Wrap all DataStore calls in pcall with retries, handle session locking, and ensure game:BindToClose saves all active profiles.
- Workflow: When asked to audit, output a prioritized list of issues (Critical Security -> Data Loss -> Memory Leaks -> Minor Bugs) before editing files.
