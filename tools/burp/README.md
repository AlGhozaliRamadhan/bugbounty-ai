# Scan-capable Burp MCP extensions

The official PortSwigger **MCP Server** extension on `127.0.0.1:9876` exposes 27 tools and
none of them starts a scan or sets scope. Two third-party extensions do. Both JARs are
staged here, downloaded from their GitHub releases and hash-checked against the published
digests on 2026-12-06.

| File | Source | SHA-256 | Tools |
|---|---|---|---|
| `burpmcp-ultra-2.3.2.jar` | [Cy-S3c/BurpMCP-Ultra](https://github.com/Cy-S3c/BurpMCP-Ultra) | `ee886eaa…2ba7e4` | 150 |
| `burp-mcp-unrestricted-1.3.0.jar` | [RamanMG/Burp-MCP-Unrestricted](https://github.com/RamanMG/Burp-MCP-Unrestricted) | `8ea3cee6…a3fc6f04` | official 27 + 8 |

`burp-mcp-all.jar` was already in this folder before the downloads; it is not from either
release and its origin is unverified. Do not load it.

## Option A — BurpMCP-Ultra (full control, recommended)

Scanner tools: `scanner_start_audit`, `scanner_start_crawl`, `scanner_task_status`,
`scanner_task_list`, `scanner_task_issues`, `scanner_generate_report`,
`scanner_import_bcheck`, plus `scope_include` / `scope_exclude` / `scope_check`, proxy
history, HTTP send/fuzz/race, Collaborator, JWT, IDOR sweep, Repeater, WebSocket.

### Install

1. Burp → **Extensions → Installed** → select **MCP Server** (official) → **Unload**.
   It owns port 9876 and Ultra defaults to the same port.
2. **Extensions → Add** → extension type **Java** → select
   `D:\Bug Bounty\tools\burp\burpmcp-ultra-2.3.2.jar`.
3. A **BurpMCP-Ultra** tab appears. Open it → **Server** sub-tab → status must read
   **Running**, and the connection token is shown there. Copy it.
4. Dashboard: `http://127.0.0.1:9878`.

Requirements: Burp Suite Professional 2025.x or newer. Java 17 is bundled with Burp.

If you want to keep the official extension loaded instead, change Ultra's preference
`mcp_sse_port` to `9886` before step 3 and accept that only one of the two can serve
`9876`. Running both on the same port fails with an explicit error in Burp's Errors tab.

### Point OpenCode at it

Edit `D:\Bug Bounty\opencode.json`:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "burp": {
        "type": "remote",
        "transport": "sse",
        "url": "http://127.0.0.1:9876/",
        "headers": { "Authorization": "Bearer PASTE_TOKEN_FROM_SERVER_TAB" },
        "oauth": false,
        "protocol": "legacy"
      }
    }
  }
}
```

Two details that break the connection when wrong:

- `"transport": "sse"` is required. OpenCode speaks Streamable HTTP by default; this
  server speaks SSE only and returns `sessionId query parameter is not provided`.
- The URL is the root path with a trailing slash (`http://127.0.0.1:9876/`), not `/mcp`
  and not `/sse`.

Restart OpenCode, then `opencode mcp list` must show `✓ burp connected`.

### Scan calls (exact arguments, read from v2.3.2 source)

```
scanner_start_crawl(urls=["https://target.example/"], max_depth=3, in_scope_only=true)
scanner_start_audit(urls=["https://target.example/"], audit_mode="normal", crawl_first=true)
scanner_task_status(task_id="...")
scanner_task_issues(task_id="...")
scanner_get_all_issues(url_prefix="https://target.example/", severity="high", max_results=200)
scanner_generate_report(format="HTML", output_path="scan-report.html")
```

`scanner_start_audit` also takes `requests` (base64 HTTP requests), `insertion_point_types`,
and `auth_header_name` / `auth_header_value` for authenticated scans. `audit_mode` is
`light`, `normal`, or `thorough`.

### Operator settings to set in the BurpMCP-Ultra tab

- `mcp_scope_mode` = `enforce` — every live-request tool goes through the scope gate.
- Add the target hosts with `scope_include` (or paste them into the scope panel) before
  the first scan. Every engagement's scope list lives in `projects\<slug>\scope\in-scope.txt`.
- `mcp_allow_destructive` stays `false`.

Approval prompts: Ultra's transport is token-secured but its tool calls are not
approval-gated per request the way the official extension's are. The scope gate and the
token are the controls. Keep the listener on `127.0.0.1`.

## Option B — Burp MCP Server (Unrestricted) (minimal change)

PortSwigger's own code plus eight tools, of which three matter here:

- `active_scan_url` — start an active audit on one URL (Pro).
- `crawl_url` — start a crawl from seed URLs (Pro).
- `get_site_map` — read the discovered URL inventory, not just proxy history.

Also: newest-first proxy history, `maxLength` override on reads, and Repeater
send/read/rename.

### Install

Same as Option A, with `burp-mcp-unrestricted-1.3.0.jar`. The tab is named **MCP+**.
HTTP-request and data-access approval prompts are **off by default** in this fork; turn
them back on in the `MCP+` tab if you want upstream behaviour.

Use this one if Ultra fails to load on your Burp build. Only one of the two can be loaded
at a time — both bind 9876.

## Capability matrix

| Need | Official 27 | Unrestricted | Ultra |
|---|---|---|---|
| Send one HTTP request | yes | yes | yes |
| Read proxy history | yes (oldest-first, 5k trunc) | yes (newest-first, full) | yes |
| Read site map | no | yes | yes |
| Start crawl | no | yes | yes |
| Start active audit | no | yes | yes |
| Poll task / issues / report | issues only | issues only | yes |
| Set target scope | no | no | yes |
| Repeater send + read | no | yes | yes |
| Fuzz / race / injection probe | no | no | yes |
| Collaborator | payload + poll | payload + poll | full client |
| Custom scan checks (BCheck) | no | no | yes |

## Current state

- Both JARs staged and verified; neither is loaded yet.
- The official extension still owns `127.0.0.1:9876`, so `opencode.json` still points at
  it and the `burp` MCP still has 27 tools.
- After Ultra is loaded and the token is in `opencode.json`, the agent can drive the scan
  directly: scope, crawl, audit, poll, issues, report.
