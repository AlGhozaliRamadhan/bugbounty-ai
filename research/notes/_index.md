---
title: Research notes index
date: 2026-10-16
type: index
status: current
verified: 2026-12-13
sources:
  - live lookups from this workspace
---

# Research notes index

One file per topic, `research/notes/<topic>.md`, dated and sourced.
**Check this list before researching a topic** — if a note exists, read it
rather than re-running the lookup.

Status values: `current`, `stale` (>6 months old, re-verify), `not researched`.

## Written

| Note | Covers | Status | Sources used |
| --- | --- | --- | --- |
| [sources.md](sources.md) | Access routes, feed paths, and 5 confirmed traps for all research sources | current | live probes |
| [_lessons.md](_lessons.md) | **Do/don't from real mistakes.** Read before any tooling work | current | this workspace |
| [tbhm-methodology.md](tbhm-methodology.md) | Bounty-hunting frame, discovery/mapping tactics, auth+session flaw list, **full 74-item Fast Testing Checklist** | current | TBHM git |
| [portswigger-techniques.md](portswigger-techniques.md) | 2024–2026 technique landscape: SAML bypass, cookie-prefix bypass, desync, URL validation, CSS exfil, WebSocket blind spots | current | PortSwigger RSS + deep reads |
| [orange-tsai-chains.md](orange-tsai-chains.md) | Multi-step chain structure — Exchange & SSL-VPN trilogies, argument injection, LFI filter chains | current | Orange Tsai Atom (100 entries) |
| [assetnote-searchlight.md](assetnote-searchlight.md) | Product-family hunting, parser targets, impact-framing. **Includes the Assetnote→Searchlight URL move** | current | slcyber.io/research |
| [cve-driven-testing.md](cve-driven-testing.md) | **CVE playbook** — payable-gate check, applicability test, verified OSV/NVD/cvelistV5 endpoints | current | live API probes |
| [idor-bola.md](idor-bola.md) | IDOR/BOLA — horizontal and vertical, parameter tampering, why two accounts are mandatory, what pays | current | PortSwigger Academy |
| [oauth-oidc.md](oauth-oidc.md) | OAuth 2.0 and OIDC — discovery endpoint, `redirect_uri` manipulation, Dynamic Client Registration SSRF, WebFinger enumeration | current | PortSwigger Academy + Academy research paper |
| [race-conditions.md](race-conditions.md) | TOCTOU patterns, cache-poisoning escalation, CSP `strict-dynamic` gadget hijack, Turbo Intruder barriers | current | Searchlight research |
| [subdomain-enumeration.md](subdomain-enumeration.md) | Method taxonomy, tool roster, CT logs, permutations. **Includes the Pentester Land JS-rendering trap** | current | Pentester Land + live probes |
| [fuzzing-parameter-discovery.md](fuzzing-parameter-discovery.md) | ffuf filters (match vs filter), the four fuzzing jobs, recursion limits, vhost discovery | current | ffuf README |
| [report-structure.md](report-structure.md) | HackerOne severity policy, report structure, what causes rejection, after-triage workflow | current | HackerOne help centre |
| [tldrsec-digest.md](tldrsec-digest.md) | Weekly digest - feed route, recent issues, the AI-security through-line | current | live feed |
| [community-tooling.md](community-tooling.md) | **Community-standard roster by phase** — which established tool to reach for instead of hand-rolling, with maintenance evidence (stars/pushed_at/archived), installed-here status, all-in-one framework caution, frozen-vs-stale test. Evidence file behind `AGENTS.md` §11.5. **2026-12-13 second-pass revision: BBOT repo resolved + installed (v3.1.0), arjun/trufflehog/gitleaks/gowitness/uncover/interactsh-client/subzy installed & smoke-tested, x8 = Rust gap** | current | GitHub API live queries 2026-12-13 + Kali installs/smoke tests |
| [security-journals-and-feeds-2026.md](security-journals-and-feeds-2026.md) | **Journal/feed roster** — PortSwigger, Orange Tsai, tl;dr sec, Searchlight, **watchTowr Labs (new, /rss/)**, Project Zero (moved feed), Pentester Land, GHSL (moved). Verified routes + Dec-2026 signal per source | current | live feed/index probes 2026-12-13 |
| [cve-casebook-2024-2026.md](cve-casebook-2024-2026.md) | **CVE casebook** — React2Shell, PAN-OS, FortiOS, Citrix Bleed, regreSSHion, Erlang SSH, PHP-CGI arg injection, Tomcat PUT, XZ, php2shell: mechanism, verified window, preconditions, transferable technique each. Includes the **OSV-404 ≠ nonexistent** trap | current | OSV + NVD API live probes 2026-12-13 |
| [ssrf.md](ssrf.md) | SSRF — hidden fetch surface (partial URLs, data formats, Referer), filter-bypass orders, redirect-loop SSRF, blind proof via interactsh OOB | current | PortSwigger Academy 2026-12-13 |
| [graphql.md](graphql.md) | GraphQL — endpoint discovery, introspection/suggestions leak, per-field authz, alias rate-limit bypass, GraphQL CSRF conditions | current | PortSwigger Academy 2026-12-13 |
| [business-logic.md](business-logic.md) | Business logic flaws — taxonomy (client-trusted data, negative quantities, workflow/state bypass), two-account method, report shape | current | PortSwigger Academy `/logic-flaws` 2026-12-13 |
| [prototype-pollution.md](prototype-pollution.md) | Prototype pollution — JSON/URL sources, sinks/gadgets, proving the chain (DOM Invader v3 context) | current | PortSwigger Academy 2026-12-13 |
| [websocket.md](websocket.md) | WebSocket testing — handshake manipulation, per-message BOLA, CSWSH/Origin validation | current | PortSwigger Academy `/websockets` 2026-12-13 |
| [mcp-security.md](mcp-security.md) | MCP server security — hidden tools, fails-open auth, session-as-auth, OAuth scoping; self-application to this workspace's servers | current | PortSwigger Academy `/mcp` 2026-12-13 |

## Not yet researched

| Topic | Likely sources |
| --- | --- |
| XSS filter bypass and CSP bypass techniques in depth | PortSwigger XSS cheat sheet |
| Report writing: worked examples of paid vs rejected | Pentester Land writeup archive |

## Conventions

```yaml
---
title: <topic>
date: <YYYY-MM-DD>        # when written
type: reference | technique | finding | index | template
status: current | stale | not researched
verified: <YYYY-MM-DD>    # last re-checked against a live source
sources:
  - <url> (<access route used>)
---
```

Notes are append-friendly. When re-verifying a stale topic, keep the original
`date`, bump `verified`, and append a dated revision note — do not silently
rewrite history.

**`date` and `verified` are different fields.** `date` is when you wrote it;
`verified` is when you last re-checked it against a live source. Never put prose
in either — `sources.md` once had `verified: 2026-10-16 (all routes probed)`
which breaks anything parsing it as a date.

## House rules for these notes

- **No raw PDFs or scraped HTML cached.** Convert to a short Markdown note.
  TBHM ships `How Do I shot Web-.pdf`, but the Markdown chapters cover the same
  ground and are linkable per-section — use those instead of the PDF.
- **Label fresh lookups vs memory** in any answer derived from these notes.
- **Record access routes that trap you**, not just the ones that work. The
  tl;dr sec soft-404, the PortSwigger HEAD-404, and Pentester Land's
  client-side rendering are all worth more to a future session than a URL list.
- If a lookup contradicts a note, **fix the note**. A wrong access route costs
  every future session a lookup — that is the entire failure `sources.md`
  exists to prevent.