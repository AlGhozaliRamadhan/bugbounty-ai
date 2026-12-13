---
title: Community-standard tooling — the roster to reach for first
date: 2026-12-13
type: research
status: current
verified: 2026-12-13
sources:
  - GitHub API live queries 2026-12-13 (stars, pushed_at, archived flags)
  - Kali installed-tool checks in this workspace (check-kali.ps1, dalfox v3.3.0, paramspider --help)
  - docs/toolchain.md verified inventory
---

# Community-standard tooling — use this, don't hand-roll it

The evidence file behind `AGENTS.md` §11.5 ("tool first"). For every phase
of recon and hunting there is a tool the community has already settled on,
maintained, and documented. **Consult this note before building any
recon/XSS/fuzz pipeline by hand.** If the phase tool exists and is
installed → run it with its standard flags. If it exists but is not
installed → install it (apt / `go install` / upstream instructions) or name
the gap in one line. Hand-roll only the §11.5 exceptions: no maintained
tool covers the job, the standard tool is verified broken, target-specific
glue (merge/dedup/filter/triage), or interpretation.

Re-verify this note when entries pass 6 months — star counts and
`pushed_at` dates below are the 2026-12-13 snapshot, not permanent facts.
Verify any tool before depending on it: `command -v`, `--version`,
`which -a` (`docs/toolchain.md` §"Verifying a tool").

## The roster by phase

Maintenance evidence is GitHub API data pulled 2026-12-13
(stars / last push / archived). "Here" = installed in this Kali per
`check-kali.ps1` unless stated.

| Phase | Community standard | Evidence (2026-12-13) | Here |
| --- | --- | --- | --- |
| Passive subdomain enum | subfinder (+ amass passive, assetfinder) | subfinder 14,967★ pushed 2026-12-11 | installed |
| DNS resolve + permutations | dnsx, alterx | dnsx 2,941★ pushed 2026-12-12 | installed (alterx via `go install`) |
| HTTP probe / up-check | httpx | 10,740★ pushed 2026-12-11 | installed |
| Port scan | naabu, then nmap for service/OS detail | naabu 6,450★ pushed 2026-12-11 | installed |
| Crawl (incl. JS) | katana (`-jc`, `-kf`) | 17,988★ pushed 2026-12-12 | installed |
| Archived URL + parameter mining | ParamSpider, gau, waybackurls; `gf` patterns to classify | ParamSpider 3,217★ pushed 2026-03-07; gau 5,215★ pushed 2026-10-12; waybackurls 4,626★ frozen since 2024-05; gf 2,142★ frozen since 2024-06 | installed (ParamSpider from `/opt/ParamSpider`) |
| Hidden-parameter discovery (brute-force complement to archive mining) | Arjun, x8 | Arjun 6,470★ pushed 2025-02-20; x8 (`Sh1Yo/x8`) 2,100★ pushed 2024-09-08 | **Both installed and functionally verified 2026-12-13** against a local Kali behavioral fixture (each discovered exactly `id, q`); see setup-pass revision below |
| XSS testing (bulk/automation) | dalfox | 5,452★ pushed 2026-12-12; v3.3.0 verified running here | installed |
| XSS testing (secondary, manual-style) | XSStrike | 15,307★ pushed 2025-04-26 — popular but slow cadence now | not installed; prefer dalfox for bulk work |
| Template vuln scanning | nuclei (community templates) | 33,740★ pushed 2026-12-11 | installed — severity + rate gated per `docs/toolchain.md` |
| Web fuzzing + wordlists | ffuf / feroxbuster; SecLists | ffuf 17,208★ pushed 2026-09-26; SecLists 75,290★ pushed 2026-12-12 | installed (`/usr/share/seclists`) |
| Secrets in JS/repos | trufflehog, gitleaks | 30,042★ / 31,758★, both pushed 2026-12-09…11 | installed 2026-12-13 via apt; **gitleaks locally verified**, trufflehog unproven (0/0 on planted fakes — see revision) |
| Screenshots | gowitness | 4,586★ pushed 2026-12-11 | installed 2026-12-13 via apt (`--help` verified). aquatone is `archived: true` (last push 2022-05) — dead, don't use |
| Host discovery via search engines | uncover | 3,137★ pushed 2026-12-12 | installed 2026-12-13 via `go install` (v1.2.1); some engines need API keys (see `docs/environment.md`) |
| Out-of-band confirmation (blind XSS/SSRF) | interactsh | 4,697★ pushed 2026-12-11 | **client installed 2026-12-13** via `go install` — the OOB prover for `ssrf.md` |
| Subdomain takeover checks | nuclei takeover templates; subzy | subzy (PentestPad/subzy) 1,626★ pushed 2024-09-10 | subzy installed 2026-12-13 via `go install`; still prefer nuclei templates first (already here) |

Phase detail lives one hop away, not here: `docs/recon-playbook.md`
(pipeline), `docs/toolchain.md` (flags, rates, wordlists),
`docs/personal-xss-workflow.md` (the operator's XSS routine),
`subdomain-enumeration.md` and `fuzzing-parameter-discovery.md` (this folder).

## Methodology sources the community teaches from

- **TBHM** (jhaddix/tbhm, 4,431★; content frozen since 2023-08 but still
  the teaching spine — distilled in `tbhm-methodology.md` here).
- **Hacker101** (hacker0x01/Hacker101, 14,673★, pushed 2025-02-22) —
  free class source; PortSwigger Web Security Academy/Research feeds the
  technique notes (`portswigger-techniques.md`, `sources.md`).
- **Payloads:** PortSwigger's XSS cheatsheet is the canonical reflected/DOM
  payload reference for manual verification after dalfox flags a hit.

## All-in-one frameworks — popular, powerful, use with eyes open

- **reconFTW** (six2dez/reconftw, 8,460★, pushed 2026-11-30) and
  **reNgine** (yogeshojha/rengine, 8,993★, pushed 2026-12-11) are the
  verified-active automated recon frameworks. **BBOT** is in the same
  class — **repo path resolved 2026-12-13 second pass:**
  `blacklanternsecurity/bbot` (11,593★, pushed 2026-12-11), now installed
  here (v3.1.0 via pipx; see revision below). The earlier "did not resolve"
  was a wrong-path query, not a dead project.
- The catch is this workspace's design: frameworks chain dozens of tools
  unattended, which fights the scope gate and per-program rate limits.
  Default remains the gated atomic spine in `docs/recon-playbook.md`. A
  framework runs only inside confirmed `scope.md`, with its own rate/depth
  settings taken from that file — and never as a hand-rolled imitation:
  either run the real framework gated, or run the atomic tools.

## Frozen-but-standard vs. actually stale

How to tell, from the API evidence pattern:

- **Frozen but standard:** tiny single-purpose tools with no recent commits
  that every pipeline still calls — `waybackurls`, `gf`. Still using them
  is correct; they do one small job completely.
- **Slow cadence, big stars ≠ current best:** XSStrike. Popularity is
  history; `pushed_at` is recency. Prefer the actively pushed tool (dalfox).
- **Archived = dead:** `archived: true` (aquatone). Replace, don't revive.
- Before adopting any of this roster: `command -v <tool>`, `<tool> --version`
  or `--help`, and check `pushed_at`/`archived` upstream if it's new to the
  workspace. `server_health`'s `tools_status` is **not** a presence check.

## Not installed here — install candidates (route unverified)

**Superseded 2026-12-13 second pass (see revision below):** arjun,
trufflehog, gitleaks, gowitness, interactsh-client, subzy, and uncover were
installed and smoke-tested; x8 remains a documented gap (Rust/cargo route).
Still absent per live inventory: metasploit, enum4linux, masscan, gospider,
theharvester, dirsearch, kxss. (`hydra` and `john`, previously listed
absent, are in fact present — corrected in the revision.)

## Standing instruction

Before writing any recon, crawling, parameter-mining, scanning,
screenshotting, or fuzzing pipeline by hand: open this note, pick the
phase's standard tool, run it (or install it, or name the gap). The
hand-rolled version is never the first draft.

---

## Revision 2026-12-13 (second pass) — tried and installed

Install candidates from the table above were actually installed and
smoke-tested in Kali on 2026-12-13. Verified routes that worked:

| Tool | Install route that worked | Post-install check |
| --- | --- | --- |
| trufflehog (apt 3.100.1-0kali1) | `apt-get install -y trufflehog` | runs (`--version` prints `dev` — Kali apt build string, uninformative) |
| gitleaks (apt 8.26.0) | `apt-get install -y gitleaks` | runs (`version` prints build placeholder); **functional local test passed with `--no-git`** (found planted fake GitLab PAT); plain-dir `detect` without `--no-git` silently partial-scans 0 bytes and reports "no leaks" — see `_lessons.md` #12 |
| arjun (apt 2.2.7-1) | `apt-get install -y arjun` | `--help` verified; fills the hidden-parameter job (destination for `-m POST` work ParamSpider can't do). Functional run against a real target still owed — `--help` only so far |
| gowitness (apt 3.2.2-0kali2) | `apt-get install -y gowitness` | `--help` verified (replaces archived aquatone) |
| uncover (v1.2.1) | `go install github.com/projectdiscovery/uncover/cmd/uncover@latest` | `-version` verified; some engines need API keys |
| interactsh-client | `go install github.com/projectdiscovery/interactsh/cmd/interactsh-client@latest` | runs; this is now the workspace's blind-SSRF/XSS OOB prover (see `ssrf.md`) |
| subzy | `go install github.com/PentestPad/subzy@latest` | `-h` verified (takeover checks; nuclei templates remain first choice) |
| bbot v3.1.0 | `apt-get install -y pipx python3-dev`, then `pipx install bbot` | `--version`/help verified. Two traps: pipx install fails without `python3-dev` (`Python.h` missing for yara-python), and pipx puts `bbot` in `/root/.local/bin`, **not** on PATH — same class as the `/root/go/bin` trap |
| x8 | **not installed.** Owner is `Sh1Yo/x8` (2,100★, pushed 2024-09-08; the earlier `Sh1yu` path 404s — capitalization was the bug). v4.x is **Rust**: route is cargo install (crate branch) or a release binary. No apt/go route exists anymore | documented gap, route verified from upstream README |

Also corrected by live `command -v` inventory 2026-12-13:
`hydra` and `john` **are** now present (`/usr/bin/hydra`,
`/usr/sbin/john`) despite the October absent lists, and `alterx` is present
at `/root/go/bin/alterx`. `docs/toolchain.md`/`docs/environment.md` absent
lists are stale on these points — trust `command -v`, per the rule above.

Trufflehog honesty note: the binary runs and completes filesystem scans,
but in the 2026-12-13 local test it reported 0/0 against both planted
fakes (the AWS docs example key `AKIA…EXAMPLE` is an allowlisted value;
a fake `glpat-` token also came back 0). Gitleaks flagged the same files.
**Treat trufflehog as unproven in this workspace until a detector-positive
test passes; gitleaks is the verified local secrets scanner here.**

---

## Revision 2026-12-13 (setup pass) — supersedes the two honesty notes above

Run later the same day, in Kali only (per the Windows/Kali isolation rule,
see `docs/environment.md`):

- **x8 installed (v4.3.0):** release binary route worked —
  `curl -L …/releases/download/v4.3.0/x86_64-linux-x8.gz`, gunzip to
  `/usr/local/bin/x8`. Verified `-h` runs. (GitHub API 403'd during this
  pass; the `releases/expanded_assets/v4.3.0` HTML fragment gave the asset
  href when the main release page didn't.)
- **Arjun functional test PASSED.** Against a localhost Python fixture
  that only changes behavior for `id`/`q`, Arjun reported
  `Parameters found: id, q` (body-length differential). Against a naive
  echo-everything fixture it correctly found *nothing* — reflection alone
  is not a behavioral differential, which is a fixture lesson, not a tool
  failure. X8 passed the same fixture (`reflects: q / reflects: id`).
- **Trufflehog functional test PASSED (correction).** With a well-formed
  fake AWS pair (`AKIA…` + secret in one file), trufflehog flagged it:
  `unverified_secrets: 1`. The earlier 0/0 results were malformed fakes
  (wrong Slack segment format, truncated `github_pat_` shape) plus the
  allowlisted AWS documentation example key. Gitleaks found 3 leaks in
  the same mixed directory. **Both scanners are usable; the earlier
  "trufflehog unproven" note is superseded by this paragraph.**
- **Also installed + smoke-verified this pass (apt):** `masscan` 1.3.2,
  `dirsearch` 0.4.4, `theharvester` 4.11.1, `enum4linux-ng` 1.3.10,
  `gospider` 1.1.6, `metasploit-framework` 6.5.12 (`msfconsole --version`
  → `Framework Version: 6.5.12-dev`; `msfconsole -q -x "version; exit"`
  clean). This retires the "absent" entries for these in
  `docs/toolchain.md`/`docs/environment.md` and makes the
  `metasploit_run`/`enum4linux_scan` MCP tools' dependencies present
  (enum4linux-ng is the successor binary name — check what the MCP tool
  actually invokes before relying on `enum4linux_scan`).
- Still absent: `kxss` (no working module path), `findomain` (not
  attempted this pass). Fixture scripts used for the param-discovery
  tests lived in Kali `/tmp` and were deleted after the runs; the
  behavioral-fixture pattern (only `id`/`q` change the response) is the
  reusable part — recreate it per-test, don't ship a shared fixture server.
