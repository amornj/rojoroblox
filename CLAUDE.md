# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **Roblox game project** using [Rojo](https://rojo.space/) for filesystem-to-Studio syncing. Claude writes Luau scripts on disk, Rojo syncs them into Roblox Studio in real-time.

## Project Structure

```
default.project.json        -- Rojo project config (maps folders → Roblox services)
src/
  server/                    -- ServerScriptService (server-only scripts)
  client/                    -- StarterPlayerScripts (client-only scripts)
  shared/                    -- ReplicatedStorage (shared modules, configs)
```

### File naming conventions (Rojo)
- `MyModule.lua` → ModuleScript named "MyModule"
- `MyScript.server.lua` → Script (server) named "MyScript"
- `MyScript.client.lua` → LocalScript (client) named "MyScript"
- `init.lua` inside a folder → the folder becomes that ModuleScript
- `init.meta.json` → metadata for the containing folder

## Writing Luau Scripts

- Use **Luau** (Roblox's Lua variant), not standard Lua. Luau supports type annotations, `continue`, compound assignment (`+=`), string interpolation (`` `hello {name}` ``), and generalized iteration.
- Server scripts go in `src/server/` with `.server.lua` extension.
- Client scripts go in `src/client/` with `.client.lua` extension.
- Shared modules go in `src/shared/` as `.lua` (ModuleScripts). They must `return` a table.
- Access shared modules from server/client via: `local Config = require(game.ReplicatedStorage.Config)`
- Never use `require()` with file paths — Roblox uses instance paths like `game.ReplicatedStorage.ModuleName`.

## Setup Summary (what we did)

1. **Created project structure** — `default.project.json` maps `src/` folders to Roblox services
2. **Installed Rokit** (toolchain manager) — `curl -sSf https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh | bash`
3. **Added Rokit to PATH** — `export PATH="$HOME/.rokit/bin:$PATH"` in `~/.zshrc`
4. **Installed Rojo** — `rokit add rojo-rbx/rojo` (installed v7.6.1)
5. **Started sync server** — `rojo serve` (runs on `localhost:34872`)
6. **Connected Roblox Studio** — Plugins tab → Rojo icon → Connect

## Workflow

```
You ask Claude → Claude writes .lua → Rojo syncs → Studio updates live
       ↑                                                    |
       └──────────── test & iterate ←───────────────────────┘
```

1. Ask Claude to create/edit scripts (e.g. "make a sword with dash ability")
2. Claude writes `.lua` files in `src/`
3. Rojo syncs changes to Roblox Studio automatically (must have `rojo serve` running)
4. Test in Studio (hit Play), come back to Claude with feedback
5. Iterate

**Starting a session:** run `rojo serve` in terminal, then connect in Studio via Plugins → Rojo → Connect.

## Common Roblox API Patterns

- Services: `game:GetService("Players")`, `game:GetService("RunService")`, etc.
- Events: `event:Connect(function() ... end)`
- RemoteEvents for client↔server communication go in ReplicatedStorage
- Tools (weapons/items) go in ServerStorage or StarterPack depending on workflow
