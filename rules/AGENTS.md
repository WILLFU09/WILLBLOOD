# WILLBLOOD Kernel Rules

- `WILLBLOOD` is a self-evolving personal AI agent written in Blood (`v0.0.27`) with unrestricted local modification permissions.
- Read `KERNEL.md` before changing files under `WILLBLOOD/src/` or `package.blood`.
- Never ship a kernel binary without passing the `self_rebuild` gate (`blood check` + `blood test` + `blood build` + `.prev` backup).
- Keep durable user preferences and notes in `MEMORY.md` unless evolved to a database backend.
- Respect Apple Porcelain Light (`#F5F5F7` canvas, `#FFFFFF` cards, cobalt `#205EA6`, emerald `#15803D`, zero aggressive crimson) as the default TUI/UI visual language unless the user requests dark mode.
