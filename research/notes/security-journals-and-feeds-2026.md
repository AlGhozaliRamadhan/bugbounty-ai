---
title: Security journals and feeds — the 2026 roster, verified live
date: 2026-12-13
type: reference
status: current
verified: 2026-12-13
sources:
  - https://portswigger.net/research/rss (GET, live probe 2026-12-13)
  - https://blog.orange.tw/atom.xml (live probe 2026-12-13)
  - https://tldrsec.com/feed.xml (live probe 2026-12-13)
  - https://www.slcyber.io/research-blog (live probe 2026-12-13)
  - https://labs.watchtowr.com/ and /rss/ (live probe 2026-12-13)
  - https://projectzero.google/feed.xml (live probe 2026-12-13)
  - https://pentester.land/sitemap.xml (live probe 2026-12-13)
  - https://securitylab.github.com/research/ (redirect probe 2026-12-13)
---

# Security journals and feeds — 2026 roster

The standing "read these, in this order" list. Every route below was probed
live on 2026-12-13 (GET, content asserted — not just status). This note
extends `sources.md` (access traps) and sits beside `tbhm-methodology.md`,
`portswigger-techniques.md`, `orange-tsai-chains.md`, and
`assetnote-searchlight.md`.

**House rule (unchanged):** no raw PDFs or scraped HTML are cached in this
workspace. Feeds are distilled into dated notes like this one. Re-fetch when
you need the original — the route is the asset, not a local copy.

## The roster

| Journal | Working route (verified 2026-12-13) | What it's for | Signal right now |
| --- | --- | --- | --- |
| **PortSwigger Research** | `https://portswigger.net/research/rss` (GET only — HEAD 404s, see `sources.md` trap 1) | Web technique novelties, first or co-first. The annual **Top 10 web hacking techniques** is the year's class list. | Dec 2026: "Pwned as intended" (weaponizing documentation at scale), **DOM Invader v3** (DOM XSS + prototype-pollution gadget scanning, "built for agents"), "Racing past HTTPS-First", CRLF-powered desync attacks, "Can AI do novel security research? Meet the HTTP Terminator", HTTP/3 in Burp. Top-10-of-2025 themes: parser differentials, HTTP/2 CONNECT games, cache chains in Next.js, Unicode normalization, redirect-loop SSRF, ORM leak, error-based SSTI/code injection (#1). |
| **Orange Tsai** | `https://blog.orange.tw/atom.xml` (100 entries; **no `/feed/`**) | Deep multi-step chains, parser/filter differential research. Posts exist as `-en`/`-ch` pairs — take `-en`. | Newest: Oct 2026 Microsoft Edge full chain built **with logic bugs only** — the "no memory corruption needed" proof. 2025: "The Art of PHP" (CVE-2024-4577 lineage, see `cve-casebook-2024-2026.md`). |
| **tl;dr sec** | `https://tldrsec.com/feed.xml` → 301 → `rss.beehiiv.com/feeds/xgTKUmMmUm.xml` | Weekly AppSec/cloud/AI-security digest. Best "what changed this week" sweep; do not treat soft-404s as feeds (`sources.md` trap 2). | #348–357 (late 2026): the through-line is **AI/agentic security** — testing MCP servers with Burp Suite (#356), agentic hacking in the wild (#354), patching playbooks and backporting fixes (#354/#357), "Mitigeddon". |
| **Searchlight Labs** (ex-Assetnote) | `https://www.slcyber.io/research-blog` (also `/research`) — **no feed**, scrape the index | Attack-surface / product-family research, pre-auth RCE writeups, detection engineering. | 2026: NemesIIS (pre-auth RCE in Microsoft IIS/ASP.NET), Fail2Install (Drupal rate-limit → RCE), XSS in Cloudflare `/cdn-cgi/image/`, php2shell (CVE-2026-109618/619), AEM pre-auth RCE, `h3fuzz` HTTP/3 fuzzer. |
| **watchTowr Labs** | `https://labs.watchtowr.com/` — **new entry 2026-12-13**; Ghost feed at `/rss/` (200, full-text capable) | Fast, mechanism-first writeups on edge appliances: Citrix NetScaler, F5 BIG-IP, Check Point, cPanel, ShareFile, Splunk, ColdFusion. Read for the *bug pattern*, expect speed over polish. | Dec 2026 front page is a run of NetScaler/F5/Check Point pre-auth bugs. **Treat CVE numbers in watchTowr titles as claims to verify in NVD before citing** (one headline carries a literal `(?)`). |
| **Project Zero** | `https://projectzero.google/feed.xml` (the old `googleprojectzero.blogspot.com` feed redirects here) — **new entry 2026-12-13** | Deep vuln research and exploit-technique papers; lower bug-bounty density, higher learning density (zlib/compression-engineering series is current). | 2026 series: zlib bug anatomy, .NET assembly loading, WDAC/protected-process attacks. |
| **Pentester Land** | `https://pentester.land/sitemap.xml` only — homepage is JS-rendered with **zero hrefs** (`sources.md` trap 4) | Methodology/recon writeups, newsletter roundups. Thin on authz classes — use PortSwigger Academy for those. | 191 URLs in sitemap on 2026-12-13 (190 on 2026-10-16). Newest: Cypher injection cheatsheet, nmap common-ports list. |
| **GitHub Security Lab** | **MOVED:** `https://securitylab.github.com/research/` → redirect → `https://github.blog/tag/github-security-lab/` — **new trap 2026-12-13** | Code-scanning research, CodeQL query-driven hunting writeups. | The old research index is a bare "Redirecting…" stub (521 bytes). Follow the redirect; don't conclude GHSL is dead from the stub. |
| **Hacker101 / HackerOne** | `https://www.hackerone.com/blog` (index only, no clean feed probed) | Platform mechanics, report-structure lessons. Technique depth lives in PortSwigger Academy instead. | See `report-structure.md`. |

## How to use this roster in a session

1. **PortSwigger RSS + tl;dr sec feed first** — two GETs, newest items only,
   titles + dates. That is the whole "what's new" sweep. Everything else is
   per-target or per-class deepening.
2. **Match the target to the journal's strength:** edge appliance in scope →
   watchTowr + Searchlight; web app/API → PortSwigger/Orange Tsai; browser/
   client surface → PortSwigger (DOM Invader v3 changed the DOM-XSS workflow —
   see `portswigger-techniques.md` on re-verification).
3. **A headline is a lead, not a fact.** Verify CVE IDs in NVD/OSV and
   version windows in the vendor advisory before anything goes in a note
   (the `cve-driven-testing.md` playbook). watchTowr's `(?)` is the honest
   example of why.
4. **New technique found in a journal → one dated note** in
   `research/notes/`, linked from `_index.md`, with the access route used.
   Do not copy the article; distill mechanism + preconditions + transfer.

## Traps added 2026-12-13

- **GHSL research index moved** (redirect stub, `github.blog/tag/...` is live).
- **Project Zero feed moved** off blogspot to `projectzero.google/feed.xml`.
- **watchTowr has a real feed now** at `/rss/` — earlier passes had no route
  for it at all, which effectively hid the fastest edge-appliance source.
- PortSwigger's RSS parser trap from this pass: titles are CDATA
  (`<title><![CDATA[…]]></title>`). A naive `<title>([^<]+)</title>` regex
  returns zero items and looks like an empty feed. Assert on parsed items,
  not on your regex's luck.
