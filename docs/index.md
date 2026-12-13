# Docs index — task to document

`docs/jax-operating-spec.md` (the former `AGENTS.md`, now holding only the
Muse Ember guidelines) has the short routing table. This is the long one,
including the research notes. Check here before concluding a topic hasn't
been researched.

## Skills and commands

### Skills (`.opencode/skills/`)

| Skill | Load it when |
| --- | --- |
| [doctor](../.opencode/skills/doctor/SKILL.md) | Freshly cloned, or asked "is this set up" / "am I ready". Runs `scripts/doctor.ps1`, reports OK/WARN/FAIL, offers fixes. |
| [scope](../.opencode/skills/scope/SKILL.md) | A target URL or hostname is named. Normalizes the input, scaffolds `recon/<host>/`, runs passive enumeration, then **stops at the scope gate** before anything touches the host. |

The `scope` skill is the canonical scope-and-recon workflow, and `doctor` is the
canonical first-run check. Both orchestrate existing scripts and docs rather
than restating them — if a command or flag is missing from one, fix the doc or
script it points at, not the skill.

### Commands (`.opencode/commands/`)

| Command | Does |
| --- | --- |
| `/doctor` | Loads the `doctor` skill, checks the setup and offers fixes |
| `/scope <url>` | Loads the `scope` skill, full flow from scratch |
| `/recon <host>` | Loads the `scope` skill, resuming at active recon |
| `/report <host>` | Confirmed bug → submittable report |
| `/lookup <topic>` | Research protocol — check the index, verify sources, write the note |

`/doctor`, `/scope` and `/recon` are deliberate delegates. The workflows live in
the skills so there is exactly one copy of each. See the no-duplication rule in
[`../CLAUDE.md`](../CLAUDE.md).

## Operational docs — `docs/`

| Doc | Read it when |
| --- | --- |
| [environment.md](environment.md) | Kali/WSL/MCP facts: the two-process model, recovery commands, verified tool inventory, wordlist paths, nmap caveats, the PowerShell→bash escaping trap. |
| [workflow.md](workflow.md) | The engagement shape: scope → recon → hunt → prove → report → retest, and where each gate stops you. |
| [recon-playbook.md](recon-playbook.md) | Runnable per-phase recon pipeline with exact commands and rate flags. |
| [toolchain.md](toolchain.md) | Which tool for which job, which rate flag to set, which wordlist to pick. |
| [personal-xss-workflow.md](personal-xss-workflow.md) | The operator's personal XSS routine, end to end: httpx up-check → katana crawl → ParamSpider parameter mining → reflection triage → dalfox bulk test → manual browser confirm. Local addition (2026-12-13), not upstream. |
| [report-writing.md](report-writing.md) | Severity rubric, structure, minimal-impact proof rules. |
| [templates/scope.md](templates/scope.md) | Canonical `scope.md` template. `new-target.ps1` copies this. |
| [templates/finding.md](templates/finding.md) | Canonical finding template. |

There is deliberately **no `powershell-bash.md`**. The escaping trap is short
enough that splitting it out only created a second place to forget it — it lives
in `docs/environment.md` under "Writing bash through PowerShell".

Deliberate overlap between docs: `environment.md` owns *what is installed and
where things live*; `toolchain.md` owns *which tool to pick and what flags to
set*. Neither restates the other. If you find yourself updating the same fact in
two files, one of them is in the wrong place.

## Research notes — `research/notes/`

Check [`_index.md`](../research/notes/_index.md) first — it lists every note with
its status and coverage. Direct links:

| Note | Covers |
| --- | --- |
| [_lessons.md](../research/notes/_lessons.md) | Real mistakes. **Read before running any tooling.** |
| [sources.md](../research/notes/sources.md) | Verified access routes for all research sources, and the traps that waste a lookup. |
| [tbhm-methodology.md](../research/notes/tbhm-methodology.md) | The 74-item Fast Testing Checklist. Auth/session flaw list. |
| [portswigger-techniques.md](../research/notes/portswigger-techniques.md) | 2024–2026 technique landscape: SAML bypass, desync, URL validation, CSS exfil. |
| [orange-tsai-chains.md](../research/notes/orange-tsai-chains.md) | Multi-step chain structure. Argument injection, filter chains. |
| [assetnote-searchlight.md](../research/notes/assetnote-searchlight.md) | Product-family hunting, parser targets, impact framing. |
| [cve-driven-testing.md](../research/notes/cve-driven-testing.md) | CVE playbook and verified OSV/NVD/cvelistV5 endpoints. |
| [community-tooling.md](../research/notes/community-tooling.md) | Community-standard tool roster by phase (evidence behind `AGENTS.md` §11.5): standard tool per job, maintenance data, installed-here status, frozen-vs-stale test. Consult before hand-rolling any pipeline. Includes the 2026-12-13 install/smoke-test revision (BBOT, Arjun, gitleaks, interactsh…). |
| [security-journals-and-feeds-2026.md](../research/notes/security-journals-and-feeds-2026.md) | Journal/feed roster verified live 2026-12-13: PortSwigger, Orange Tsai, tl;dr sec, Searchlight, watchTowr, Project Zero, Pentester Land, GHSL (moved). |
| [cve-casebook-2024-2026.md](../research/notes/cve-casebook-2024-2026.md) | CVE casebook: mechanism + verified OSV/NVD window + preconditions + transferable technique for 10 cases (React2Shell → php2shell). |
| [ssrf.md](../research/notes/ssrf.md) | SSRF hunting: hidden fetch surface, filter-bypass orders, redirect-loop SSRF, blind OOB proof. |
| [graphql.md](../research/notes/graphql.md) | GraphQL testing: endpoint/introspection discovery, per-field authz, alias rate-limit bypass, CSRF conditions. |
| [business-logic.md](../research/notes/business-logic.md) | Business logic flaw taxonomy + two-account hunting method (Academy `/logic-flaws`). |
| [prototype-pollution.md](../research/notes/prototype-pollution.md) | Prototype pollution: sources, sinks/gadgets, proving the chain. |
| [websocket.md](../research/notes/websocket.md) | WebSocket testing: handshake manipulation, per-message authz, CSWSH. |
| [mcp-security.md](../research/notes/mcp-security.md) | MCP server security: hidden tools, fails-open auth, OAuth scoping (Academy `/mcp`). |

## Where new knowledge goes

| You learned | Put it in |
| --- | --- |
| A technique, tool flag, or wordlist choice | `docs/recon-playbook.md` or `docs/toolchain.md` |
| A source URL, feed path, or access trap | `research/notes/sources.md` |
| A vulnerability class or bug pattern | `research/notes/<topic>.md`, dated and sourced |
| A mistake you actually made | `research/notes/_lessons.md`, numbered and appended |
| Something about a specific host | `recon/<host>/notes.md`, append-only |
| A confirmed vulnerability | `recon/<host>/findings/` |

## Conventions for docs

- Frontmatter: `title`, `date`, `type`, `status`, `verified`, `sources`.
- `date` is when it was written. `verified` is when it was last re-checked
  against a live source. They are different fields — never put prose in a date.
- `status` is `current`, `stale` (>6 months, re-verify), or `not researched`.
- Pointers, not encyclopedias. Detail belongs one hop away, linked.