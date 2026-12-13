---
title: MCP server security — testing the tools that test for you
date: 2026-12-13
type: technique
status: current
verified: 2026-12-13
sources:
  - https://portswigger.net/web-security/mcp (Academy headings probed live 2026-12-13)
  - https://tldrsec.com/feed.xml (#356 "Testing MCP Servers with Burp Suite", live probe 2026-12-13)
---

# MCP server security

Distilled from PortSwigger Academy's MCP topic (verified live 2026-12-13)
— new enough that it explains the current tl;dr sec through-line
("Testing MCP Servers with Burp Suite", #356). Directly relevant here:
this workspace runs Burp, Kali, and other MCP servers, several bound to
localhost with varying auth (see `docs/environment.md`, `BURP-MCP.md`).

## The shape of the risk

An MCP server exposes *tools* (actions an LLM/agent can invoke),
*resources* (readable context), and *prompts* (templates) to a client.
The Academy's security framing, in test order:

1. **Tool authorization.** Tools execute with the server's privileges,
   not the user's intent. Testing questions:
   - Are destructive tools (shell, file write, scan) gated at all, or
     callable by any connected client?
   - **Hidden tools are not restricted tools** (Academy's heading):
     a tool omitted from `tools/list` for one client/session may still
     be *callable* by name. Enumerate names; don't trust the listing.
   - Tool *descriptions* are untrusted input to the agent — a poisoned
     description is a prompt-injection channel (tool-description
     attacks). Read descriptions like you'd read HTML comments from a
     stranger.
2. **Beyond tools: resources, prompts, server information.**
   Resources/prompts leak context (files, env-shaped data, internal
   docs); server info (name/version/tooling metadata) fingerprints
   the deployment. Test each surface for data the operator didn't
   mean to publish to the client.
3. **Authentication that fails open.** The classic: an auth check that
   errors → allowed. Test with missing, malformed, and expired tokens/
   session IDs; watch for "invalid session → treated as anonymous
   full access" shapes.
4. **Session IDs used for authentication.** If a session identifier
   doubles as the auth credential, session fixation/prediction becomes
   auth bypass. Check entropy, binding, and whether sessions survive
   what they should expire on.
5. **OAuth vulnerabilities in MCP servers.** Remote MCP over HTTP +
   OAuth (discovery, token audience, redirect handling) — the
   `oauth-oidc.md` checklist applies, plus MCP-specific token scoping:
   does one token mint access to *all* tools, including destructive
   ones the user never consented to?

## Local (self-)application

For servers *we* run (Burp `127.0.0.1:9876`, Kali `127.0.0.1:5000`):

- Localhost binding is a control, not a boundary: any local process —
  and any web page that can reach localhost (DNS rebinding / CSWSH
  shapes, see `websocket.md`) — is a potential client. Audit what a
  *local unauthenticated* client can invoke (destructive tools
  especially) before trusting the bind address.
- The Burp MCP approval gates and the Kali scope gate exist precisely
  because "the agent asked" is not an authorization model. Keep them.
- When testing an MCP server in a program's scope: enumerate tools,
  try calling hidden/undocumented names, check destructive-tool
  gating, and read resources/prompts for leakage — in that order,
  inside `scope.md`, minimal proof.

## Related

- `oauth-oidc.md` — OAuth testing checklist for remote MCP auth.
- `websocket.md` — cross-site/localhost-reach attack shapes.
- `security-journals-and-feeds-2026.md` — tl;dr sec MCP coverage.
