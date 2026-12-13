# Bug bounty projects

One subfolder per engagement: `projects\<slug>\`. **Every project has its own subfolders and its own identity files.** Nothing is shared across projects; scope, evidence, secrets, notes, findings, and reports stay inside the project's own folder.

- **Template:** `projects\_template\` (copy it; see `projects\_template\README.md`; scaffold with `tools\New-Project.ps1`).
- `_`-prefixed folders (e.g. `_template`) are not real projects.
- Folder name = `slug`, matching `project.json.slug` and `PROJECT.md`.

## Which project is meant — how an AI decides

Resolve, in order:

1. **Working directory.** If inside `projects\<slug>\`, that's the project.
2. **Explicit mention.** Match what the operator says against `slug`, `name`, `aliases`, `programUrl` host, or folder name in `project.json`. 
3. **Index.** Scan `project.json` / `PROJECT.md` / the table below.
4. **Ambiguous?** Ask. Never assume one project's scope/evidence applies to another.

OpenCode automatically loads `projects\<slug>\AGENTS.md` inside that folder (combined with workspace `D:\Bug Bounty\AGENTS.md`, no conflict resolution — per-project files must not contradict root; project scope files win on scope). Before testing, read `AGENTS.md`, `PROJECT.md`, `project.json`, `scope\program-brief.md`, `scope\in-scope.txt`, `scope\out-of-scope.txt`. See root **section 15**.

## Index

| Project | Slug | Platform | Status | Program URL |
|---|---|---|---|---|
| _(none yet)_ | | | | |
