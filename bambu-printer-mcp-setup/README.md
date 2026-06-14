# Bambu Lab Printer MCP — Setup

Turnkey setup to control your **Bambu Lab printer** from an MCP client
(Claude Desktop or Claude Code) using
[`@rowbotik/bambu-printer-mcp`](https://github.com/DMontgomery40/bambu-printer-mcp).

Once configured you can chat with your local MCP client to **slice STLs,
upload pre-sliced `.gcode.3mf` files, start/pause/resume/cancel prints,
manage AMS filament, read temps/status, and grab camera snapshots.**

---

## ⚠️ Read this first — where this has to run

The MCP server talks to the printer over your **local network**:

- **MQTT over TLS** on port `8883` (commands + status)
- **FTPS (implicit TLS)** on port `990` (file upload/download)

That means the server **must run on a machine on the same LAN as the
printer** — your home PC/Mac, a Raspberry Pi, etc. It will **not** work
from a cloud sandbox or any machine that can't reach the printer's IP.

So the workflow is:

1. Run the MCP server on a local machine next to the printer.
2. Point a **local** MCP client at it (Claude Desktop, or `claude` CLI
   running on that same machine).
3. Send print jobs by chatting with that client.

---

## Prerequisites

- **Node.js 18+** (`node -v` to check) — the server runs via `npx`.
- **BambuStudio** installed (you have this) — needed for the slicing tools.
- **Printer in LAN-Only Mode with Developer Mode enabled** (see below).
- **ffmpeg** in `PATH` — only needed for camera snapshots on X1 / H2 series.

### Enable LAN access on the printer

On the printer's touchscreen:

1. **Settings → General → enable "LAN Only Mode"** (or keep cloud, but LAN
   access must be on).
2. **Settings → General → enable "Developer Mode" / "LAN Mode" access code.**
3. Note the **Access Code** shown there, the printer's **IP address**
   (Settings → Network), and the **Serial Number** (Settings → Device, or
   on the sticker / in BambuStudio).

These three values map to `BAMBU_TOKEN`, `PRINTER_HOST`, and
`BAMBU_SERIAL` in `.env`.

---

## Quick start

```bash
# 1. Copy the env template and fill in your printer details
cp .env.example .env
$EDITOR .env

# 2. Sanity-check connectivity + config (no print is sent)
./setup.sh

# 3. Wire the server into your MCP client (see below), then restart it.
```

### Configure your MCP client

**Claude Desktop** — merge the contents of
[`claude_desktop_config.json`](./claude_desktop_config.json) into your
config file, filling in your values. Config file location:

- macOS: `~/Library/Application Support/Claude/claude_desktop_config.json`
- Windows: `%APPDATA%\Claude\claude_desktop_config.json`

Then fully quit and reopen Claude Desktop.

**Claude Code (CLI, run locally)** — the repo ships an
[`.mcp.json`](./.mcp.json); run `claude` from this folder and it will pick
up the server, or register it globally:

```bash
claude mcp add bambu-printer -- npx -y @rowbotik/bambu-printer-mcp
```

(then set the env vars in your shell or in the client config).

---

## Verifying it works

In your MCP client, ask:

> "What's my Bambu printer's status?"

The client should call `get_printer_status` and report temps / state. If
that works, try a print with a pre-sliced file:

> "Upload and print `~/models/benchy.gcode.3mf` on plate 1."

---

## Common print workflows

| You want to… | Ask the client to… | Tool(s) used |
|---|---|---|
| Print an already-sliced file | "Print `benchy.gcode.3mf`" | `print_3mf` / `upload_gcode` + `start_print_job` |
| Slice an STL then print | "Slice `benchy.stl` for PLA and print it" | `slice_stl` → `print_3mf` |
| Check status | "What's the printer doing?" | `get_printer_status` |
| Manage filament | "What's loaded in the AMS?" | `get_printer_filaments`, `resolve_3mf_ams_slots` |
| Stop a run | "Cancel the current print" | `cancel_print` |

Full tool list is in [`TOOLS.md`](./TOOLS.md).

---

## Promoting this to its own repo

This folder is self-contained. To make it a standalone repo:

```bash
cp -r bambu-printer-mcp-setup ~/bambu-printer-mcp-setup
cd ~/bambu-printer-mcp-setup
git init && git add . && git commit -m "Initial Bambu MCP setup"
gh repo create bambu-printer-mcp-setup --private --source=. --push
```

`.env` is git-ignored so your access code won't be committed.

---

## Credits / upstream

- MCP server: [`@rowbotik/bambu-printer-mcp`](https://github.com/DMontgomery40/bambu-printer-mcp)
  (npm: `@rowbotik/bambu-printer-mcp`)
- Alternative (lighter, control-only): [`@griches/bambu-mcp`](https://github.com/griches/bambu-mcp)
