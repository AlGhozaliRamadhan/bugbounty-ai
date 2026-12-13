---
title: SSRF — server-side request forgery, hunting notes
date: 2026-12-13
type: technique
status: current
verified: 2026-12-13
sources:
  - https://portswigger.net/web-security/ssrf (Academy headings probed live 2026-12-13)
  - https://portswigger.net/research/rss (Top 10 web hacking techniques of 2025 — #3 redirect-loop SSRF; live probe 2026-12-13)
---

# SSRF — hunting notes

Distilled from PortSwigger Academy's SSRF reference (verified live
2026-12-13) plus the 2025 technique landscape. Fills the "SSRF in depth"
slot in `_index.md`. Technique only — test inside a confirmed `scope.md`,
minimal proof, no internal-network exploration beyond proving the primitive.

## What it is

The server fetches a URL (or otherwise originates a request) partly
controlled by the attacker. Two jobs, always separate them in a report:

1. **Against the server itself** — read local files/responses the server
   can reach but you cannot (cloud metadata, `file://`, loopback admin).
2. **Against other back-end systems** — the server as a pivot to internal
   services that trust it (admin panels, metadata-adjacent APIs, internal
   HTTP services with no auth).

Impact is set by *what the server can reach*, not by the URL parameter
alone. The same bug is informational against a locked-down egress proxy
and critical against a permissive VPC.

## Where the surface hides (recon checklist)

Academy flags the non-obvious fetch points; these are the ones keyword
greps for `url=` miss:

- **Partial URLs in requests** — the app builds `https://internal/`
  + your input; look for path/fragment injection past the trusted prefix.
- **URLs inside data formats** — XML external entities, SVG image loads,
  JSON webhook callbacks, PDF/HTML renderers fetching remote assets,
  RSS/import-from-URL features, oEmbed/link-unfurling.
- **The `Referer` header** — some stacks fetch/log/validate it server-side;
  a header you fully control is an SSRF input nobody parameter-mines.
- Redirect followers — any feature that follows redirects server-side is
  SSRF-by-proxy: your URL is allowlisted, the 30x target is not.
- Image/file import, webhook testers, "fetch preview", SSO discovery
  (document fetching / WebFinger-style endpoints), and update checkers.

`katana -jc` + ParamSpider/`gau` surface most of these as URLs under
parameters like `url`, `uri`, `callback`, `redirect`, `feed`, `imageUrl`,
`dest`, `continue` — then check *which fetch actually happens server-side*
(only a timing/OOB signal proves it; see blind detection below).

## Filter bypass playbook

Defenses fail in predictable orders. In testing order:

1. **Blacklist-based filters** — alternate spellings the filter doesn't
   know: `0x7f.0.0.1`, octal/decimal IP forms, `[::1]`, `localhost`
   variants, `@` userinfo confusion (`https://expected@attacker`), URL
   encoding the parser decodes but the filter doesn't.
2. **Whitelist-based filters** — anything the trusted suffix/prefix lets
   through: `https://expected.attacker.com`, path traversal after the
   host (`https://expected/../`), fragment tricks, and **open redirects on
   the whitelisted host used as a hop** (Academy's named bypass).
3. **Redirect loops (2025 novelty)** — PortSwigger's Top-10-2025 #3:
   SSRF through HTTP redirect loops, where the loop makes the fetcher
   land on internal targets across many hops/requests. The lesson
   generalizes: *count the fetcher's hops, not just your URL* — a fetcher
   that follows N redirects is a fetcher whose effective host you don't
   fully choose on hop 1.
4. **Parser differentials** — the filter parses the URL one way (regex,
   `urlparse`), the fetcher (curl, Java `HttpURLConnection`, Go) another
   way. `@`, `#`, backslashes, and embedded credentials are the classic
   wedges. This is the same family as the PHP-CGI case in
   `cve-casebook-2024-2026.md` — three parsers, three opinions.

Record *which parser each side uses* in the finding. "Filter bypassed"
without the differential is a claim; with it, it's a mechanism.

## Blind SSRF — proving the primitive without a response

Most real SSRF is blind: no body comes back. Proof options, in order:

1. **OOB callback (preferred).** Point the fetch at your own listener and
   let it call *you*: an `interactsh-client` domain (installed in this
   workspace 2026-12-13 — see `community-tooling.md` revision) gives you a
   unique subdomain per test; a DNS/HTTP interaction proves the server
   fetched, from its IP, at your time. One attempt, one domain, logged.
2. **Timing/error differentials** — internal-vs-external latency and
   error-message differences distinguish "reached a closed port" from
   "reached a live internal service." Weaker proof; corroborate.
3. **Full-response SSRF** — if the body *does* return (metadata-style
   features), one minimal read is enough: prove you can read a value you
   shouldn't, then stop. Do not enumerate internal services or pull data
   sets. The report needs the primitive, not the harvest.

Blind-OOB proof is also the *scope-safe* proof: you never touch a third
party's internal network beyond the single fetch the bug itself makes.

## Impact framing for the report

State, in order: (a) the input and the fetch it triggers (request/response
pair), (b) what the server reached that you could not, proven minimally,
(c) which of the two jobs above this is, (d) the parser/filter differential
if a bypass was needed. "Server made a request to my domain" alone is a
blind-SSRF primitive report — label it exactly that; don't inflate it
into internal-network access you didn't prove.

## Related

- `oauth-oidc.md` — Dynamic Client Registration SSRF via discovery-shaped
  endpoints; SSRF inputs often hide in auth-adjacent fetching.
- `cve-casebook-2024-2026.md` — encoding/parser-differential cases
  (CVE-2024-4577) are the same root family.
- `docs/toolchain.md` — `interactsh-client` and `uncover` entries.
