---
title: WebSocket testing — handshake, messages, cross-site WebSockets
date: 2026-12-13
type: technique
status: current
verified: 2026-12-13
sources:
  - https://portswigger.net/web-security/websockets (Academy headings probed live 2026-12-13; singular /websocket 404s)
---

# WebSocket testing

Distilled from PortSwigger Academy (verified live 2026-12-13). Fills the
"WebSocket testing methodology" slot in `_index.md`. Access trap: the
singular slug `/web-security/websocket` 404s; the working path is
`/web-security/websockets`.

## Why WebSockets get tested differently

A WebSocket is a long-lived, bidirectional channel whose **handshake is
HTTP but whose messages are not**. Most WAFs, scanners, and authz
checks are built for the request/response world; the WS world inherits
the handshake's cookies and then operates by message type. Burp's WS
tools (intercept/modify/replay/generate messages and connections) are
the workspace-relevant surface — this is also the Burp exception to the
Kali-only rule, since Burp runs on Windows (see `docs/environment.md`).

## Test sequence

1. **Map the connection.** Capture the handshake: URL, `Origin`,
   cookies/tokens sent, `Sec-WebSocket-Key`. Note what authenticates
   the *connection* — often just the session cookie at handshake time,
   nothing after.
2. **Manipulating messages.** Each message type is an API endpoint in
   miniature: intercept, modify (IDs! this is BOLA over WS — swap
   object IDs in messages with the second account's connection), fuzz
   arguments the way you'd fuzz REST params. XSS/SQLi/command sinks
   behind message handlers are tested per-message-type, not per-URL.
3. **Replay and generate.** Replay a legitimate message in a wrong
   state (after logout, after approval, with the other account) —
   state-machine gaps over WS are logic flaws with a persistent
   channel (`business-logic.md` applies verbatim).
4. **Manipulating the handshake.** Origin header values, missing/
   extra cookies, downgraded subprotocols: does the server validate
   `Origin` at all? (Feeds step 5.) Does auth happen only at handshake,
   so a connection opened pre-login keeps working post-logout?
5. **Cross-site WebSockets (CSWSH).** The browser SOP does **not**
   apply client→WebSocket connections the way it applies to fetch:
   any origin can open a WS to any server with the victim's cookies
   if the server doesn't check `Origin`. A state-changing WS app
   without Origin validation = CSRF-equivalent over WS. Proof shape:
   a page on *your* origin opening the socket with victim cookies and
   one state-changing message landing — in a lab/second account.

## Impact framing

Name the exact gap: missing Origin check (CSWSH), missing per-message
authz (BOLA over WS), missing handshake re-validation (stale-connection
auth), or an injection sink behind a message handler. "WebSocket found"
is recon; the message-level diff with two accounts is the finding.

## Related

- `business-logic.md` — WS state machines are logic-flaw territory.
- `idor-bola.md` — message-embedded IDs are object IDs.
- `docs/environment.md` — Burp-on-Windows exception and MCP setup.
