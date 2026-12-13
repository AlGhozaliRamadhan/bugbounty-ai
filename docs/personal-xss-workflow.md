---
title: My XSS Workflow — what I personally do
date: 2026-12-13
type: playbook
status: current
verified: 2026-12-13 (dalfox v3.3.0, katana/httpx/paramspider flags checked against installed builds)
sources: installed tool help output in Kali (`dalfox url --help`, `katana -h`, `paramspider --help`)
---

# My XSS Workflow — What I Personally Do

My own routine for hunting XSS, written down so I run the same steps every
time instead of improvising per target. Built on this workspace's tools:
httpx and katana for the live surface, ParamSpider for the archived
parameter surface, dalfox for the actual XSS testing, and my own eyes in a
browser for the verdict. A scanner hit is a hypothesis, never a finding —
nothing goes into `findings/` until I reproduce it manually.

## Rule zero — scope first, every time

1. Scaffold the target: `.\scripts\new-target.ps1 -Target <host>` (Windows side).
2. Fill `recon/<host>/scope.md` from the program brief **before any active
   testing**: in-scope hosts, rate limit, excluded classes/endpoints.
3. No host gets touched because it resolved. A subdomain ParamSpider or
   katana digs up is a lead, not authorization. Only listed hosts in
   `scope.md` get probed, crawled, or fuzzed.

All output goes inside `recon/<host>/` on D:. Scratch work in Kali lives in
the per-target dir (`sh "/mnt/d/Bug Bounty/scripts/scratch.sh" init "$TARGET"`),
never a shared `/tmp/work`. Paths with the space in `D:\Bug Bounty` are
always quoted.

```bash
TARGET=example.com
OUT="/mnt/d/Bug Bounty/recon/$TARGET"
```

## Step 1 — Is the server even up?

Before anything: confirm the target answers, and learn what it is, with httpx.

```bash
httpx -u "https://$TARGET" -sc -title -td -location -silent
```

- No answer / NXDOMAIN / all timeouts → stop here, note it in `notes.md` as
  a dead end, don't hammer it later as if it were live.
- Status, title, and tech stack tell me where to point the next steps.
  For a list of candidate hosts: `httpx -l hosts.txt -sc -title -td -silent -o live.txt`
  and only crawl/probe what actually answers.

## Step 2 — Katana: crawl what's live right now

ParamSpider (next step) only knows history. Katana shows the current
surface, including JS-driven endpoints the archives never saw.

```bash
katana -u "https://$TARGET" -d 2 -jc -kf all -silent -o "$OUT/urls.txt"
```

- `-jc` (JS crawl) is non-negotiable — half the interesting endpoints hide
  in JS files.
- `-kf all` pulls `robots.txt`/`sitemap.xml` too, but needs depth ≥ 3 to
  actually visit them, so run `-d 3` when I use it.
- Authenticated surface: add `-H "Cookie: <from my own test account>"`.
  Never a real user's session.
- After this run I have the current URLs in `recon/<host>/urls.txt`.

## Step 3 — ParamSpider: mine the archives for parameters

My main parameter source. Wayback's index has years of URLs with query
strings — including endpoints the current crawl never touches.

```bash
cd "$SCRATCH"
paramspider -d "$TARGET"            # writes results/<domain>.txt
paramspider -d "$TARGET" -s         # stream to terminal instead of file
paramspider -l domains.txt          # several domains at once
paramspider -d "$TARGET" -p '"><svg'  # placeholder instead of default FUZZ
```

- The `-p` placeholder is my favourite trick: archived parameter *values*
  are replaced with my marker, so every URL that comes back is already in a
  testable shape for reflection checks.
- Output is URL-per-line with parameters. I copy the finished file into
  `"$OUT/params-raw.txt"` — never a glob copy, never straight from a shared dir.
- ParamSpider only queries the web archives (Wayback CDX), not the target,
  so this step is passive. If the CDX endpoint stalls/retries (it does,
  often), note it and move on — don't sit there burning the session.
- Installed in Kali from `/opt/ParamSpider` (`pip install .` from the
  clone); `paramspider --help` shows `-d/-l/-s/--proxy/-p`.

## Step 4 — Merge, dedup, filter the boring out

```bash
cat "$OUT/urls.txt" "$OUT/params-raw.txt" \
  | grep -E '\?' \
  | grep -viE '\.(png|jpe?g|gif|svg|css|woff2?|ttf|ico|pdf)(\?|$)' \
  | sort -u > "$OUT/xss-candidates.txt"
wc -l "$OUT/xss-candidates.txt"
```

- Only URLs with `?` reach XSS testing — no parameter, no injection point
  (path-segment reflection gets tested manually in Step 6).
- Dedup is not cosmetic: the same endpoint from three sources scanned
  three times wastes rate budget. `sort -u` every time.
- This file is the hunting list. Dead ends get logged in `notes.md` so the
  next session doesn't re-run them.

## Step 5 — Reflection triage by hand (before any scanner)

Dalfox is fast but noisy. Ten minutes of my own eyes first saves an hour of
false positives.

1. Pick the interesting few URLs (search, redirect, profile, error pages,
   anything echoing input back).
2. Send one unique marker per parameter: `?q=bbxss7f3a` — and read the raw
   response (`curl -s "URL" | grep -o 'bbxss7f3a.*'`) to see **where** it
   lands and in what context:
   - HTML body (unencoded) → classic reflected XSS candidate.
   - Inside `"` / `'` attribute → need to break the attribute first.
   - Inside a `<script>` string literal → need to break the JS string.
   - URL-encoded / HTML-entity encoded / stripped → payload has to survive
     that encoding, or it's probably a dead end.
3. For DOM: view-source is not enough. Check whether page JS reads
   `location.search`/`location.hash`/`document.URL` and writes it to a sink
   (`innerHTML`, `document.write`, `insertAdjacentHTML`, `eval`,
   `setTimeout(string)`, `href =` javascript:). Location-only reachability
   is what makes it DOM XSS.
4. Only candidates that survive this triage go to dalfox in bulk. The rest
   get a `notes.md` line: tested, where it reflected, why it's dead.

## Step 6 — Dalfox: bulk-test the candidates

Yes, dalfox is still good. v3.3.0 is what's installed here, it's the
current major line, and it's still the tool I reach for: parameter
discovery mining, reflection + AST-based DOM XSS checks, WAF-evasion
payload generation, and browser-verified POC output in one binary.

Bulk run over my Step-4 candidate list:

```bash
dalfox file "$OUT/xss-candidates.txt" --silence \
  --only-poc "v,r,a" \
  --rate-limit <scope.md rate> \
  -o "$OUT/dalfox-out.txt"
```

- `--silence` = only POC lines, no log flood. `--only-poc "v,r,a"` keeps
  vulnerable / reflected / AST-DOM hits and throws away informational noise.
- `--rate-limit` is set from `scope.md`, not from what dalfox can survive.
  Mass-scanning at max speed is how accounts and IPs get banned.
- One-off target instead of a file: `dalfox url "https://$TARGET/search?q=test" --silence`
- WAF in the way? Second pass with `--waf-evasion` on the specific URLs
  that blocked — not as a default, it changes payloads everywhere.
- Speed trick for huge lists: `--skip-mining-dom` skips the DOM-mining pass
  (AST DOM XSS still runs; the skip flag that disables that exists too —
  use it only when I deliberately don't want DOM checks).
- Treat every line of output as a lead. Dalfox POC = "this reflected and
  executed in the test browser", which is strong — but I still open it
  myself in Step 7 before believing it.

## Step 7 — Manual confirm in a real browser (the verdict)

This is where findings are actually made or killed.

1. Open the dalfox POC URL in a browser, logged in with **my own test
   account** wherever auth matters.
2. Confirm execution is mine and in the victim's origin: alert/copy proof
   in the page context, not a reflection in source.
3. Read the context again and minimise the payload — smallest string that
   executes, in that exact context (body / attribute / JS string / DOM sink).
4. Check scope/class rules in `scope.md` one more time: self-XSS only,
   requires user interaction beyond opening the link, login-only pages,
   excluded classes — all of these downgrade or kill the report regardless
   of what executed.
5. Capture evidence: full URL, parameter, context screenshot, minimal POC,
   timestamp. Redact cookies/tokens — evidence stores names, never values.
6. Only now does it become a finding: one file per bug in
   `recon/<host>/findings/` (from `docs/templates/finding.md`), impact
   written from what I proved, not from a severity guess.

## Step 8 — Close the loop in notes.md

Append, never rewrite: what ran, rates used, which candidates are dead and
why, which parameters reflected where, what's still untested. The next
session (often me, three weeks later) starts from `notes.md` and
`xss-candidates.txt` — not from zero, and never by re-running a dead end
because nobody wrote it down.

## Running commands — environment notes for myself

- Kali MCP `execute_command` execs directly (no shell): `;`, pipes and
  `&&` turn into literal arguments. One simple command per call, or write a
  script file (LF endings) into Kali `/tmp` and run `bash script.sh`.
- Go binaries (`gau`, `waybackurls`, `gf`, `jaeles`, `alterx`) live in
  `/root/go/bin` — source `/etc/profile.d/gobin.sh` in every shell that
  needs them. Dalfox/katana/httpx/paramspider are on PATH normally.
- If the kali MCP errors, that's environment first: `.\scripts\check-kali.ps1`.
