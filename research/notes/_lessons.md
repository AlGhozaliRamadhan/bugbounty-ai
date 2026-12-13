---
title: Lessons learned — do / don't
date: 2026-10-16
type: reference
status: current
verified: 2026-10-16
sources:
  - mistakes made during the initial workspace setup and research pass
---

# Lessons learned — do / don't

Written from actual mistakes made on 2026-10-16 while setting up this
workspace. Not hypothetical. Each entry says what went wrong, why it mattered,
and the rule.

---

## 1. Never write an access route you haven't verified

**DON'T:** claim a site has an RSS feed because blogs usually do.

I wrote into `sources.md`: *"Assetnote — Ghost blog. Has an RSS feed, which
beats scraping the HTML archive."* Ghost blogs often do. Assetnote did not.
Probing later showed `/rss/`, `/feed/`, `/atom.xml`, `/index.xml`, `/rss.xml`
**all 404** — and the domain had moved entirely (301 → `slcyber.io`).

**Why it mattered:** the note was going to be trusted by a future session and
would have silently wasted a lookup every time.

**DO:** probe every access route before it goes in a note. Status, final URL
after redirects, and whether the response actually *contains* the expected
elements. Record the trap too — "no feed, scrape the index" is as useful as
"here's the feed."

---

## 2. Never use HEAD to check whether a site is alive

**DON'T:** use `Method Head` for a liveness sweep.

PortSwigger Research returned **404 to HEAD** and **200 to GET**. A HEAD sweep
reports a live, important source as dead.

**DO:** probe with GET. If you must use HEAD, fall back to GET on any non-2xx
before concluding anything.

---

## 3. A 200 status does not mean the page exists

**DON'T:** trust `StatusCode == 200` as proof of a valid response.

tl;dr sec returns **HTTP 200** for `/feed`, `/rss.xml`, and `/atom.xml` — each
redirects to `https://tldrsec.com/?404=/rss.xml`, a 404 *page* with a 200
status and zero `<item>` elements.

**DO:** assert on content, not status. Check for the elements you expect
(`<item>`, `<entry>`) and confirm the final URL isn't a `?404=` pattern.

---

## 4. Stay in your lane — confirm scope before deep-diving

**DON'T:** spend a long stretch diagnosing the Kali MCP when the task was
research.

I diagnosed a broken MCP, traced it to an uninstalled package, and produced
three findings — then got told: *"your job here to manage the research, not
mcp."* The findings were real, but unrequested, and they'd gone in the wrong
direction for the whole middle of the session.

**DO:** read the task, do that task. If you notice a genuine problem
adjacent to it, **report it briefly and ask** — don't expand into it. Depth is
only helpful when pointed the right way.

Related: if a question goes unanswered, don't paper over it by launching
unrequested work. Note that it's blocked and stop.

---

## 5. Write bash to a file; don't pass it inline through PowerShell

**DON'T:** inline complex bash in `wsl ... bash -lc "..."`.

Cost me three failed calls:
- `&&` / `||` inside the string were parsed by **PowerShell** as statement
  separators → `ParserError`
- `$()` subexpressions expanded by PowerShell instead of bash
- `cmd < file` → `The '<' operator is reserved for future use` (PowerShell has
  no input redirection)

**DO:** write the script to a temp file, then pipe it:
```powershell
Get-Content "C:\...\probe.sh" -Raw | wsl -d kali-linux -u root -e bash -s
```
Escaping bugs disappear, and the script is readable and re-runnable.

---

## 6. Watch for self-matching diagnostics

**DON'T:** use `pgrep -f <pattern>` when `<pattern>` appears in the command
you're running.

`pgrep -f 'kali-server-mcp'` run via `bash -lc` **matches the bash process
holding that very string**. It reports RUNNING unconditionally. Worse, the
bracket trick `[k]ali-server-mcp` *also* self-matched — because the same
command line contained the plain string elsewhere.

**DO:** test the thing you actually care about — the port:
```bash
ss -lnt | grep -q ':5000'
```
And when a diagnostic can match its own invocation, cross-check with a second,
independent method before believing it.

---

## 7. Harvest in code, not in context

**DO:** process fetched pages inside the sandbox — strip tags, extract
headings and `<code>` blocks, cap lengths — and return the *distillation*.

Pulling TBHM's 12 chapters and PortSwigger's 40-post feed returned a 74-item
checklist and two deep reads while keeping the raw HTML out of context.

**DON'T:** dump raw HTML or full file listings into the conversation. Extract
what you need; you can always re-fetch.

---

## 8. Check the shape of what a helper returns before chaining

A fetch bug: `const t = await r.text()` then `await r.body.text()` →
`Cannot read properties of undefined`. Consumed a call.

**DO:** one read per response. If you need a second pass, fetch twice or
buffer once and parse from the buffer.

---

## 9. Freshness beats confidence

**DO:** label answers as fresh-lookup vs memory, and re-verify anything
load-bearing.

This is the whole reason for the research protocol. Assetnote's move is the
proof case: I "knew" the blog, and the blog had relocated to a company
(`Searchlight Cyber`) whose research index lives at a different path. Training
knowledge was not just stale, it was *quietly wrong in a way that didn't
announce itself*.

---

## 10. A shared scratch directory will contaminate your results

**DON'T:** run recon out of one fixed path, `/tmp/work`, for every target and
every session.

On 2026-10-16 a `www.example.com` subdomain enumeration ran `subfinder -d
example.com -o sf.txt` in `/tmp/work`. An earlier session that same day had been
reconning **`example.org`** and left its own `sf.txt`, `resolved.txt`,
`naabu_quick.txt` and `nuclei.log` behind. The new run read 753 lines of which a
chunk belonged to that other program. Nothing errored. The file had a current
mtime, the count looked plausible, and the pipeline carried on.

It was only caught on review, when `example.org` turned up in output about a
different target.

**Why it mattered:** generic filenames (`sf.txt`, `resolved.txt`, `live.txt`,
`urls.txt`) collide across targets *and* across sessions. Worse, the documented
copy step was a glob — `cp -v /tmp/work/*.txt "$OUT/"` — which would have filed
the other target's leftovers into this target's durable `recon/` record.

**DO:** use per-target scratch, and guard it.

```bash
S="/mnt/d/Bug Bounty/scripts/scratch.sh"
SCRATCH=$(sh "$S" init <target>)      # refuses if the dir already has content
cd "$SCRATCH"
sh "$S" check <target> <file>...     # exit 1 if any host is off-domain
```

The *refuses if dirty* behaviour is the important half: it turns a silent mix-up
into a loud stop. And copy results back by **explicit filename**, never a glob.

### The same run had a second, unrelated bug: `grep 'domain$'` is not a membership test

Filtering with `grep 'example\.com$'` also accepted **`notexample.com`** —
`grep` matches substrings, and `notexample.com` ends with those characters.

**DO:** anchor it. A host belongs to a domain if it *is* that domain or sits any
number of labels beneath it:

```sh
grep -E "^([^.]+\.)*example\.com$"
```

That accepts `a.b.example.com` and rejects `notexample.com`.
`scripts/scratch.sh check` wraps exactly this.

### And the third: I "fixed" a file by inverting the grep

Rebuilding a list I had just clobbered, I ran `grep -vE` (keep the non-matching
lines) where the intent was `grep -E` (keep the matching ones) — keeping the 2
bad lines and discarding the 701 good ones.

**DO:** check the direction of a negation before running it, and `wc -l`
immediately after any rebuild. That is the cheapest guard there is. It only came
out well because the archived raw sources were still on disk — **archive scratch
before clearing it, don't delete it.**

---

## 11. Kali `execute_command` execs the first token — wrap shell syntax in `sh -c`

**DON'T:** send a bare shell builtin or a compound line as the command.

On 2026-12-13, `execute_command({command: "command -v nmap"})` failed with
`[Errno 2] No such file or directory: 'command'`, and a leading
`. /etc/profile.d/gobin.sh; …` failed with `Permission denied: '.'`. The
MCP server execs the first token directly; shell builtins (`.`, `command`,
`for`, `source`) are not binaries and do not exist as files.

**DO:** wrap anything shell-shaped in an explicit shell:

```text
sh -c '. /etc/profile.d/gobin.sh; for t in nmap httpx; do command -v $t; done'
```

This supersedes the older "runs under /bin/sh" description in
`docs/environment.md` for the `sh -c` form — both shapes exist in the
wild, so if a call fails with `Errno 2` naming your first word, that word
was exec'd, not interpreted. Wrap it.

---

## 12. A scanner that scans 0 bytes and says "no leaks" is a failed scan, not a clean one

**DON'T:** trust a green summary line without the byte/record count.

On 2026-12-13, `gitleaks detect --source /tmp/bbtest1` (a plain directory,
not a git repo) printed `ERR [git] fatal: not a git repository`, then
`scanned ~0 bytes (0)`, then `no leaks found in partial scan` — exit
advertising cleanliness for a scan that never read a file. The fix was one
flag: `--no-git`, after which the same directory produced a correct hit on
a planted fake token.

**DO:** read the scanned-bytes line before the verdict line. 0 bytes /
0 files / "partial scan" + "no findings" = rerun with correct flags. Same
family as lesson 3 (200 ≠ exists): assert on what the tool actually
consumed, not on its summary mood.

---

## 13. pipx installs off-PATH, and native wheels need the dev headers first

**DON'T:** assume `pipx install <tool>` puts the binary where shells look,
or that it will compile unaided.

BBOT's install on 2026-12-13 failed twice, instructively:

1. `yara-python` wheel build died on `Python.h: No such file or directory`
   — fixed by `apt-get install -y python3-dev` **before** `pipx install`.
2. Success still left the binary at `/root/.local/bin/bbot`, which is not
   on PATH (`pipx` warns, easy to miss in a `tail -15`).

**DO:** for pipx tools in Kali: install `python3-dev` (+ the library dev
package the error names) first, install, then either run `pipx ensurepath`
or call the full path — and add `/root/.local/bin` to the same mental list
as `/root/go/bin` ("installed but invisible to non-login shells").

---

## When in doubt

1. Probe it before asserting it.
2. Assert on content, not status codes.
3. Do the task you were given; flag the rest, don't absorb it.
4. Write down what you got wrong — the next session reads these notes instead
   of repeating the mistake.