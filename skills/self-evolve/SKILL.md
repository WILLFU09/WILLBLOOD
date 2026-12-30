---
name: self-evolve
description: >-
  Inspect, edit, verify, rebuild, or roll back WILLBLOOD's own Blood kernel and
  Antigravity plugin files. Use when the user asks WILLBLOOD to add features,
  modify its own tools, TUI, LLM providers, memory engine, or undo a kernel upgrade.
---
# WILLBLOOD Self-Evolution Procedure

Follow this safe, compiler-gated loop whenever modifying WILLBLOOD's own codebase:

1. **Inspect Kernel DNA**:
   - Call `self_inspect` (or read `KERNEL.md` and `src/`).
   - Check current source files (`src/main.blood`, `src/mcp_server.blood`, `src/llm.blood`, `src/tools.blood`, `src/agent.blood`, `src/tui.blood`, `src/tests.blood`).
2. **Edit Idiomatic Blood (`v0.0.27`)**:
   - Obey Blood's 5 core laws: no `let mut` (locals are mutable by default), `mut`/`move` at call sites, `//` comments only (`/* */` is rejected), `.len()` method, `needs { ... } fails { ... }` effect rows, and `priv fn` for internal helpers.
   - Add unit tests in `src/tests.blood` for any new behavior or tool.
3. **Verify, Atomically Swap & Optionally Push to GitHub (`self_rebuild` / `self_publish`)**:
   - Call `self_rebuild` with a concise `reason` (set `push: true` or call `self_publish` / `bin/willblood publish` to also commit and push the verified upgrade to GitHub).
   - The gate automatically records a git checkpoint, backs up the current binary to `willblood.prev`, runs `blood check` and `blood test`, compiles `willblood.next`, atomically swaps it into place (and syncs `${WILLBLOOD_DATA_DIR}/bin/willblood` when running as a plugin), appends to `EVOLUTION.log`, and (when publishing) commits & pushes non-ignored changes to `origin`.
   - If `blood check` or `blood test` fails, read the exact compiler diagnostic, fix the code, and re-run. The live binary and GitHub remote stay untouched until all checks pass.
   - To pull upgrades from another machine and rebuild locally, call `self_sync` (or `bin/willblood sync`).
4. **Rollback if Needed**:
   - Call `self_rollback` (or run `bin/willblood rollback`) to instantly restore `willblood.prev`.
5. **Update `KERNEL.md`**:
   - If you added new files, tools, or commands, update `KERNEL.md` so future turns stay accurately self-aware.
