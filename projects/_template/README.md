# Bug bounty project template

This folder is the scaffold for a new bug bounty project. It is **not itself a project** - `_`-prefixed folders under `projects/` are ignored.

## Create a new project

Preferred - run the scaffold script (Windows PowerShell):

```powershell
powershell -NoProfile -File "D:\Bug Bounty\tools\New-Project.ps1" -Slug example-com -Name "Example" -Platform hackerone -ProgramUrl "https://hackerone.com/example"
```

It copies this folder to `projects\<slug>\`, renames `AGENTS.md.template` to `AGENTS.md`, replaces every token, sets `project.json`, and writes a fresh project `README.md`. Tokens: `{{PROJECT_NAME}}`, `{{PROJECT_SLUG}}`, `{{PROJECT_PLATFORM}}`, `{{PROGRAM_URL}}`, `{{CREATED_DATE}}`.

Manual fallback:

1. Copy this `_template` folder to `projects\<slug>\`, where `<slug>` is a short lowercase id for the target (e.g. `example-com`).
2. Rename `AGENTS.md.template` to `AGENTS.md`.
3. Replace every token listed above.
4. Fill `PROJECT.md`, `project.json`, then snapshot the real program policy into `scope\program-brief.md`, `scope\in-scope.txt`, `scope\out-of-scope.txt`. Record source URL + fetch date.
5. Add the project to the index in `projects\README.md`.
6. Put test-account credentials in `secrets\` (gitignored), never in tracked files.
7. Point Burp at `burp\<slug>.burp` (gitignored).

## Folder map

```
<slug>/
  AGENTS.md          per-project agent instructions (from AGENTS.md.template)
  PROJECT.md         human project card
  project.json       machine-readable identity + scope pointers
  .gitignore         secrets, *.burp, noise
  scope/             program-brief.md, in-scope.txt, out-of-scope.txt, assets.md
  recon/             domains, subdomains, urls, params, downloaded JS/artifacts, tool logs
  evidence/          flat captures: requests, responses, screenshots (redact secrets)
  findings/          FINDING-TEMPLATE.md, one file per finding, its PoC script
  reports/           REPORT-TEMPLATE.md + submitted reports
  burp/              <slug>.burp project file + notes (gitignored)
  secrets/           target credentials/tokens (gitignored)
```

## How an AI knows which project this is

- Folder name = slug; `AGENTS.md` inside says "you are project X"; `project.json` has `slug`/`name`/`aliases`; `PROJECT.md` restates it.
- OpenCode loads `projects/<slug>/AGENTS.md` automatically when working inside the folder; workspace `D:\Bug Bounty\AGENTS.md` always also applies. See root **section 15**.
