# Bug Bounty AI

Local, authorized bug-bounty workspace for an AI coding agent (Claude Code, OpenCode, Codex, Cursor — anything reading `AGENTS.md` + shell). **Kali holds the tools; this repo holds the rules** — which tool, in what order, against what, and what gets written down. Runs entirely on your machine. MIT.

| Side | Owns |
|---|---|
| **Kali (WSL2 `kali-linux`)** | All tool work: installs, scans, tests, fixtures — via `kali` MCP. |
| **Windows** | Writing things down + workspace management only: notes/docs, git/`gh`, editor. |
| **Burp Suite (Windows, the exception)** | `burp` MCP on `127.0.0.1:9876` — see [`BURP-MCP.md`](BURP-MCP.md), [`tools/burp/README.md`](tools/burp/README.md). |

Rule and rationale: [`docs/environment.md`](docs/environment.md) § *Windows/Kali isolation*.

## Why scaffolding, not a better model

| Agent failure | Fix in this repo |
|---|---|
| **Recons unauthorized hosts** — recon finds more than the program lists; more ≠ in scope. | [`recon/<host>/scope.md`](recon/README.md) gate: passive enum free (3rd-party APIs/CT logs), active work (ports/HTTP/fuzz) halted until *you* confirm. Scope is never inferred. |
| **Answers from memory** — techniques, feeds, OSV/NVD windows move; confident recall predates the CVE. | [`research/notes/`](research/notes/_index.md): 24 dated notes, verified routes in [`sources.md`](research/notes/sources.md), fresh-vs-memory must be stated. |
| **Loses the thread** — dead ends retried, sessions restart at zero. | Append-only `notes.md` per target/project + [`_lessons.md`](research/notes/_lessons.md) (13 lessons: cause → fix). |
| **Form-letter reports** — triaged, not paid. | [`docs/report-writing.md`](docs/report-writing.md), [`research/notes/report-structure.md`](research/notes/report-structure.md), minimal-impact proof. |
| **Cross-target contamination** — shared `/tmp/work` once filed target A's `subfinder` output under B. | [`scripts/scratch.sh`](scripts/scratch.sh): one scratch dir per target, refuses reuse, domain-checks results before filing. |

Design invariants: workspace rules live in **one file** (`docs/jax-operating-spec.md` — [`AGENTS.md`](AGENTS.md) itself now holds only the Muse Ember guidelines; `CLAUDE.md`/`opencode.json`/`.opencode/` are wiring, never copies) · scope gate is a **stop**, not a suggestion · mistakes become **scripts/lessons**, not reminders.

## Quick start

**Requirements:** Windows 10/11 + WSL2 · PowerShell 5.1/7+ · disk: `seclists` ≈1.9 GB (`setup-kali.ps1 -Full` ≈25 GB) · an `AGENTS.md`-reading agent. Linux/macOS get docs+notes; PowerShell/`kali` wiring is Windows-built.

```powershell
wsl --install kali-linux --no-launch                 # 1. Kali in WSL (add --location D:\WSL\Kali off C:)
git clone https://github.com/AlGhozaliRamadhan/bugbounty-ai.git; cd bugbounty-ai
.\scripts\setup-kali.ps1                              # 2. 33 pkgs + mcp-kali-server; -Packages httpx,nuclei to add, -Full for kali-linux-full
.\scripts\doctor.ps1                                  # 3. OK/WARN/FAIL/SKIP; -SkipKali pre-WSL, -Strict for CI
# 4. Fix opencode.json bridge path to your checkout (ships pointing at author's machine; quote paths — "Bug Bounty" has a space)
# 5. Read docs/environment.md, open folder in your agent, start Burp first if using burp MCP (then OpenCode)
```

The doctor line that matters: `recon/ is ignored` — without it, the first `git add .` publishes unpublished recon + the paying program's name. Verify anytime:

```powershell
git status --ignored --short recon/ projects/ secrets/
```

## Daily workflow

```powershell
.\scripts\doctor.ps1                                  # first, every time
.\scripts\new-target.ps1 -Target api.example.com -Program "HackerOne #12345"
# fill recon\api.example.com\scope.md BEFORE touching the host → confirm scope → recon via kali MCP (rate flags in docs/toolchain.md)
# log wins AND dead ends in recon\api.example.com\notes.md (append-only, never rewrite)
```

OpenCode commands (delegate to skills/playbooks — one copy of each workflow):

| Command | Does |
|---|---|
| `/doctor` | Setup check + safe fixes |
| `/scope <url>` | Normalize → scaffold `recon/<host>/` → passive enum → **stop at gate** |
| `/recon <host>` | Resume at active recon (scope confirmed) |
| `/report <host>` | Confirmed bug → submittable report |
| `/lookup <topic>` | Index → verify live source → write dated note |

Engagement shape: scope → recon → map → hunt → prove (smallest sample) → report → retest — [`docs/workflow.md`](docs/workflow.md). Runnable pipeline: [`docs/recon-playbook.md`](docs/recon-playbook.md). Personal XSS routine (httpx→katana→ParamSpider→dalfox→manual): [`docs/personal-xss-workflow.md`](docs/personal-xss-workflow.md).

## Two lanes of work (never mixed)

| Lane | Path | Use for | Public? |
|---|---|---|---|
| **Recon** | `recon/<hostname>/` | One host's ephemeral run: `scope.md` gate, `notes.md`, `findings/`, raw dumps, screenshots, PoCs. Folder = exact hostname. | **No — gitignored** (`recon/*/*`), templates only. |
| **Projects** | `projects/<slug>/` | One program/engagement: `project.json`, `PROJECT.md`, per-project `AGENTS.md`, `scope/`, `evidence/`, `findings/`, `reports/`, `secrets/`, `burp/<slug>.burp`. | Template public in `projects/_template/`; real projects local. |

Project resolution (agent): cwd inside `projects/<slug>/` → explicit slug/name/alias/programUrl match → `projects/README.md` index → ask. Never blend two projects' scope/evidence. Scaffold: [`tools/New-Project.ps1`](tools/New-Project.ps1); full rules: [`projects/README.md`](projects/README.md).

## Layout (72 tracked files)

```text
AGENTS.md  CLAUDE.md(@AGENTS.md)  opencode.json(kali+burp MCP)  .opencode/{commands,skills}  LICENSE(MIT)
docs/        decided here: environment · workflow · recon-playbook · toolchain · report-writing · personal-xss · templates/{scope,finding}
research/    decided out there: 24 notes/ (see below) — dated, sourced, freshness-tracked; no raw PDFs/HTML cached
recon/       per-host, local only (recon/README.md is the tracked layout doc)
projects/    per-engagement template (_template/) + README/index; real slugs stay local
scripts/     doctor.ps1 · setup-kali.ps1 · check-kali.ps1 · new-target.ps1 · scratch.sh · kali-mcp-bridge.sh
tools/       New-Project.ps1 · burp/ (README+config example; JARs gitignored, local only)
BURP-MCP.md  Burp limits, approval model, UI fallbacks — read before touching Burp
```

`docs/` = what *we* decided (changes when practice does) · `research/notes/` = what the *outside* decided (changes when upstream does) · root [`AGENTS.md`](AGENTS.md) holds only the Muse Ember guidelines; the operator's Jax spec moved verbatim to [`docs/jax-operating-spec.md`](docs/jax-operating-spec.md) and the upstream original is preserved at [`docs/bugbounty-ai-AGENTS.md`](docs/bugbounty-ai-AGENTS.md). Never duplicate a fact across files — point instead.

## Tooling (Kali; pick standard tool first, never hand-roll)

Spine: `subfinder`/`amass`/`assetfinder` → `dnsx -a -resp` → `naabu`/`nmap -sS -T3` → `httpx -title -tech-detect -sc` → `katana -d 3 -jc` → `gau` → `ffuf` (+`feroxbuster`) → `nuclei -rate-limit` → `dalfox`/`sqlmap` (manual first). **Every rate-flagged tool gets a flag** (`ffuf -rate 50`, `nuclei -rate-limit 50`, `naabu -rate 1000`…) — program limit in `scope.md` wins. Full flags/wordlists: [`docs/toolchain.md`](docs/toolchain.md).

Installed + smoke/functional-verified 2026-12-13 (see [`research/notes/community-tooling.md`](research/notes/community-tooling.md)): `bbot` 3.1.0 (pipx, `/root/.local/bin/bbot` — off PATH), `arjun`+`x8` (param discovery, both pass local fixture), `gitleaks`+`trufflehog` (secrets), `interactsh-client`, `uncover`, `subzy`, `gowitness`, `masscan`, `dirsearch`, `theharvester`, `enum4linux-ng`, `gospider`, `metasploit-framework` 6.5.12. Still absent: `findomain`, `kxss`. Traps: Kali `execute_command` execs first token → wrap in `sh -c '…'`; `enum4linux_scan` MCP may want old binary name; wordlists `/usr/share/{seclists,wordlists}` — inventory in [`docs/environment.md`](docs/environment.md).

## Research system

Start at [`research/notes/_index.md`](research/notes/_index.md) (status per note) + [`docs/index.md`](docs/index.md) (task → doc). 24 notes cover: TBHM 74-item checklist · PortSwigger/Orange Tsai/Searchlight techniques · IDOR/BOLA, OAuth/OIDC, SSRF, GraphQL, business logic, prototype pollution, WebSocket, race conditions, MCP security · subdomain/fuzzing/param discovery · CVE playbook (`cve-driven-testing.md`) + casebook 2024–2026 (`cve-casebook-2024-2026.md`: mechanism, verified OSV/NVD window, preconditions, transferable technique) · journal/feed roster 2026 (`security-journals-and-feeds-2026.md`) · report structure · community tooling roster. Conventions: frontmatter `title/date/type/status/verified/sources`; `date`≠`verified`; fix the note when a lookup contradicts it. Only gaps left: XSS/CSP-bypass depth, paid-vs-rejected worked examples.

## Safety & publish boundary

**Allowed:** passive enum freely; active probing only post-gate, rate-limited, minimal proof. **Never:** inferred scope, DoS/social-engineering/persistence on private programs, secrets echoed (reference by name; `secrets/`, `*.burp`, `.env*`, keys gitignored), staged JARs published (`tools/burp/*.jar` local; sources+SHA-256 in its README). Official Burp MCP cannot start scans/set scope/forward intercept — UI clicks in [`BURP-MCP.md`](BURP-MCP.md) §0; scan-capable extensions documented there. Program rules override defaults where stricter. Nothing runs unattended against a live host.

## Agent wiring

| File | Who |
|---|---|
| `AGENTS.md` (Muse Ember guidelines only) | Everyone — portable format |
| `docs/jax-operating-spec.md` (former Jax AGENTS, verbatim) | Workspace rules+routing — read after AGENTS |
| `CLAUDE.md` (`@AGENTS.md` import) | Claude Code |
| `opencode.json` (`kali` local + `burp` remote MCP) | OpenCode |
| `.opencode/commands/` `/doctor /scope /recon /report /lookup` | OpenCode |
| `.opencode/skills/` `doctor`, `scope` | OpenCode (portable — port them) |

No slash-command harness? Use [`docs/recon-playbook.md`](docs/recon-playbook.md) phases + `scripts/doctor.ps1` standalone. Different filename wanted? Add a stub pointing at `AGENTS.md`.

## Troubleshooting pointers

Kali MCP dead / WSL idle / PATH / `/mnt/d` slowness / PowerShell→bash quoting → [`docs/environment.md`](docs/environment.md) + [`scripts/check-kali.ps1`](scripts/check-kali.ps1). Burp not connected / approval denied / "scan this" → [`BURP-MCP.md`](BURP-MCP.md). Tool choice/flags/wordlist → [`docs/toolchain.md`](docs/toolchain.md). *Before running any tooling, read [`_lessons.md`](research/notes/_lessons.md).*
