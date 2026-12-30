# WILLBLOOD

**A minimal, self-evolving personal AI agent kernel written in [Blood](https://blood-lang.org/) (`v0.0.27`).**

> **一切从简的“活体种子”**：6 个核心 `.blood` 文件编译成单个原生二进制 `willblood`，默认无限权限（`UNRESTRICTED`），自带编译/测试安全门禁、原子替换热重启、一键回滚与 **GitHub 自动提交推送（`self_publish`）**。先用起来，再边用边让它修改自己的内核持续进化。

---

## Dual-Mode Architecture（双形态，单一 Blood 内核）

| Mode | How it runs | Quota & UI |
|---|---|---|
| **Mode A · Antigravity Plugin** | `agy plugin install ./WILLBLOOD` — mounts `willblood mcp` via pure-Blood stdio MCP (`pkg/mcp` + `pkg/mcp/stdio`), custom primary agent `agents/willblood.md`, skill `/self-evolve`, and `rules/AGENTS.md` | Uses your **Antigravity App / CLI (`agy`) / IDE** quota & UI natively; uses `${PLUGIN_DATA}/bin/willblood` writable overlay so self-upgrades take effect immediately |
| **Mode B · Standalone Porcelain TUI / CLI** | `./bin/willblood` (Apple Porcelain Light `#F5F5F7` TUI, optional `/theme dark`) or `./bin/willblood ask "..."` | Uses official **`agy` headless CLI** (`--output-format stream-json --dangerously-skip-permissions`) by default to consume your Antigravity quota (`/usage`, `/models`), plus `/provider openai\|anthropic\|gemini` fallback |

---

## 6-File Kernel DNA (`src/`)

```text
WILLBLOOD/
├── plugin.json                # Official Antigravity v1 plugin manifest
├── mcp_config.json            # Pure-Blood stdio MCP server launcher config
├── scripts/willblood-mcp.sh   # Writable-overlay launcher (prefers live rebuilt binary)
├── scripts/install-to-app.sh  # One-command local installer for Antigravity App & CLI
├── agents/willblood.md        # Custom Antigravity agent (mainAgent: true, eager policy)
├── skills/self-evolve/        # /self-evolve self-modification runbook
├── rules/AGENTS.md            # Always-on kernel & Porcelain aesthetic rules
├── KERNEL.md                  # ★ Self-blueprint read by WILLBLOOD before editing itself
├── MEMORY.md                  # Plain-text persistent memory (evolve to SQLite whenever you want)
├── package.blood              # Blood v0.0.27 manifest + locked official packages
└── src/
    ├── main.blood             # Unified entry: tui (default), mcp, ask, inspect, rebuild, publish, sync, rollback, usage
    ├── mcp_server.blood       # Pure-Blood dual-era stdio MCP server (pkg/mcp + mcp.stdio)
    ├── llm.blood              # Antigravity `agy` headless NDJSON + OpenAI / Anthropic / Gemini (pure-Blood TLS 1.3)
    ├── tools.blood            # Unrestricted primitives + compiler-gated self_rebuild / self_publish / self_sync / self_rollback
    ├── agent.blood            # Autonomous ReAct loop + JSONL session persistence + KERNEL.md/MEMORY.md injection
    ├── tui.blood              # Apple Porcelain Light TUI (pkg/tui) with non-blocking `fork` worker + Dark toggle
    └── tests.blood            # Full offline test suite (MemFs, Mock LLM, MCP protocol, headless TUI audit)
```

---

## Quick Start

### 1. One-Command Install into Antigravity App (Recommended)

Clones `WILLFU09/WILLBLOOD` to `~/WILLBLOOD` (writable Git repo for local self-evolution & GitHub auto-push), installs Blood `0.0.27` if missing, builds `bin/willblood`, and registers the plugin into **Antigravity App** & **CLI**:

```sh
curl -fsSL https://raw.githubusercontent.com/WILLFU09/WILLBLOOD/main/scripts/install-to-app.sh | sh
```

Or install directly from GitHub via `agy` CLI (auto-syncs to **Antigravity App → Plugins → Installed**):

```sh
agy plugin install https://github.com/WILLFU09/WILLBLOOD
```

After installing, open **Antigravity App → Plugins → Installed → WILLBLOOD** (or select custom agent **`willblood`** / invoke `/self-evolve`), or run `agy --agent willblood` in terminal.

### 2. Prerequisites (Manual Build)
- **Blood `0.0.27`** (`curl -fsSL https://blood-lang.org/install.sh | sh && export PATH="$HOME/.blood/bin:$PATH"`)
- **Clang 16+** (Xcode Command Line Tools on macOS, or `clang` on Linux — pure-Blood TLS needs no OpenSSL C library)
- **Antigravity App / CLI (`agy`)** signed in once with Google (for default Antigravity quota), or an `OPENAI_API_KEY` / `ANTHROPIC_API_KEY` / `GEMINI_API_KEY`

### 3. Manual Build & Test
```sh
git clone https://github.com/WILLFU09/WILLBLOOD.git ~/WILLBLOOD
cd ~/WILLBLOOD
blood test
blood build -o bin/willblood
agy plugin install ~/WILLBLOOD
# (If agy CLI is not on PATH, symlink directly for Antigravity App:)
# mkdir -p ~/.gemini/config/plugins && ln -s ~/WILLBLOOD ~/.gemini/config/plugins/willblood
```

### 4. Use Standalone Porcelain TUI / CLI (Mode B)
```sh
# Optional: copy config template
cp willblood.example.toml willblood.toml

# Launch Apple Porcelain Light TUI (default uses Antigravity `agy` quota)
./bin/willblood

# Or run single-turn CLI commands
./bin/willblood inspect
./bin/willblood usage
./bin/willblood ask "Inspect your own kernel and suggest the first upgrade"
```

---

## Self-Evolution & Auto-Push to GitHub

Every self-modification passes through the same **Blood compiler + test gate** before touching the live binary or pushing to GitHub:

```text
Edit src/*.blood ─▶ Git Checkpoint ─▶ blood check ─▶ blood test ─▶ blood build (.next)
                                                                       │
                 ┌─ [Any failure: abort, live binary & GitHub untouched]
                 ▼
         Backup .prev ─▶ Atomic swap bin/willblood (+ plugin overlay) ─▶ Optional git commit & push
```

- **Local self-upgrade**: `self_rebuild` tool / TUI `/rebuild [reason]` / CLI `./bin/willblood rebuild [reason]`
- **Self-upgrade + GitHub push**: `self_publish` tool / `self_rebuild(push: true)` / TUI `/push [reason]` / CLI `./bin/willblood publish [reason]` (or set `auto_push = true` in `willblood.toml` / `WILLBLOOD_AUTO_PUSH=1`)
  - `.gitignore` ensures secrets (`willblood.toml`, `.env`), local sessions (`.willblood/`), and binaries (`bin/`) are never pushed.
- **Sync from GitHub & rebuild** (multi-machine evolution): `self_sync` tool / TUI `/sync` / CLI `./bin/willblood sync`
- **Instant rollback**: `self_rollback` tool / TUI `/rollback` / CLI `./bin/willblood rollback`

---

## TUI Slash Commands & Shortcuts

| Command / Key | Action |
|---|---|
| `/usage` | Check live Antigravity quota (`agy usage --json`) |
| `/models` / `/model <slug>` | List Antigravity models or switch active model |
| `/provider <name>` | Switch between `antigravity`, `openai`, `anthropic`, `gemini` |
| `/theme porcelain\|dark` · `Ctrl+T` | Toggle Apple Porcelain Light (default) / Flexoki Dark |
| `/inspect` | Inspect Kernel DNA files, evolution generation, and backup status |
| `/rebuild [note]` | Run compiler/test gate and hot-reload upgraded binary |
| `/push [note]` | Run gate, swap binary, and git commit + push to GitHub |
| `/sync` | Pull latest commits from GitHub and rebuild locally |
| `/rollback` | Restore `bin/willblood.prev` immediately |
| `Ctrl+B` · `PgUp`/`PgDn` · `Ctrl+Q` | Toggle sidebar · Scroll conversation · Quit |

---

## License

MIT — see [LICENSE](LICENSE).
