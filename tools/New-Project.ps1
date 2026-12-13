<#
.SYNOPSIS
    Scaffold a new bug bounty project from projects\_template.
.DESCRIPTION
    Copies projects\_template to projects\<Slug>, renames AGENTS.md.template -> AGENTS.md,
    replaces {{TOKENS}}, sets project.json identity fields, and prints next steps.
    Does not touch anything outside -ProjectsRoot. Fails if the target already exists.
.EXAMPLE
    powershell -NoProfile -File "D:\Bug Bounty\tools\New-Project.ps1" -Slug example-com -Name "Example" -Platform hackerone -ProgramUrl "https://hackerone.com/example"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Slug,

    [string]$Name = "",

    [ValidateSet("hackerone","bugcrowd","intigriti","yeswehack","immunefi","synack","private","other","")]
    [string]$Platform = "",

    [string]$ProgramUrl = "",

    [string]$ProjectsRoot = "",

    [string]$TemplateRoot = ""
)

$ErrorActionPreference = "Stop"

# PS 5.1 leaves $PSScriptRoot empty inside param() defaults under [CmdletBinding()]; resolve here.
$scriptRoot = Split-Path -Parent $PSCommandPath
if ([string]::IsNullOrWhiteSpace($ProjectsRoot)) { $ProjectsRoot = Join-Path $scriptRoot "..\projects" }
if ([string]::IsNullOrWhiteSpace($TemplateRoot)) { $TemplateRoot = Join-Path $scriptRoot "..\projects\_template" }

# --- validate slug -----------------------------------------------------------
$Slug = $Slug.Trim().ToLowerInvariant()
if ($Slug -notmatch '^[a-z0-9][a-z0-9-]{0,63}$') {
    throw "Slug must match ^[a-z0-9][a-z0-9-]{0,63}$ (lowercase, digits, hyphens; no leading hyphen). Got: '$Slug'"
}
if ($Slug.StartsWith("_")) { throw "Slug must not start with '_' (reserved for non-project folders like _template)." }

if ([string]::IsNullOrWhiteSpace($Name)) { $Name = $Slug }

$ProjectsRoot = (Resolve-Path -LiteralPath $ProjectsRoot).Path
$TemplateRoot = (Resolve-Path -LiteralPath $TemplateRoot).Path
$Target = Join-Path $ProjectsRoot $Slug

if (-not (Test-Path -LiteralPath $TemplateRoot -PathType Container)) {
    throw "Template not found: $TemplateRoot"
}
if (Test-Path -LiteralPath $Target) {
    throw "Target already exists: $Target"
}

$created = (Get-Date).ToString("yyyy-MM-dd")

# --- copy template -----------------------------------------------------------
New-Item -ItemType Directory -Path $Target | Out-Null
Copy-Item -Path (Join-Path $TemplateRoot "*") -Destination $Target -Recurse -Force

# rename AGENTS.md.template -> AGENTS.md
$agentsTemplate = Join-Path $Target "AGENTS.md.template"
$agentsTarget   = Join-Path $Target "AGENTS.md"
if (Test-Path -LiteralPath $agentsTemplate) {
    Move-Item -LiteralPath $agentsTemplate -Destination $agentsTarget -Force
}

# --- token replacement -------------------------------------------------------
$tokens = @{
    "{{PROJECT_NAME}}"     = $Name
    "{{PROJECT_SLUG}}"     = $Slug
    "{{PROJECT_PLATFORM}}" = $Platform
    "{{PROGRAM_URL}}"      = $ProgramUrl
    "{{CREATED_DATE}}"     = $created
}

$textExtensions = @('.md','.txt','.json','.template','.gitignore','')
Get-ChildItem -LiteralPath $Target -Recurse -File | ForEach-Object {
    $fileExt = $_.Extension
    $fileName = $_.Name
    $isText = $textExtensions -contains $fileExt.ToLowerInvariant() -or $fileName -eq '.gitignore' -or $fileName -eq '.gitkeep'
    if (-not $isText) { return }
    try {
        $content = [System.IO.File]::ReadAllText($_.FullName)
    } catch { return }
    $original = $content
    foreach ($key in $tokens.Keys) {
        $content = $content.Replace($key, [string]$tokens[$key])
    }
    if ($content -ne $original) {
        [System.IO.File]::WriteAllText($_.FullName, $content)
    }
}

# --- set project.json identity ----------------------------------------------
$projectJsonPath = Join-Path $Target "project.json"
if (Test-Path -LiteralPath $projectJsonPath) {
    $proj = [System.IO.File]::ReadAllText($projectJsonPath) | ConvertFrom-Json
    $proj.slug        = $Slug
    $proj.name        = $Name
    $proj.status      = "active"
    $proj.platform    = $Platform
    $proj.programUrl  = $ProgramUrl
    $proj.created     = $created
    $proj.lastUpdated = $created
    $proj.burpProject = "burp/$Slug.burp"
    $json = $proj | ConvertTo-Json -Depth 10
    [System.IO.File]::WriteAllText($projectJsonPath, $json)
}

# --- fresh per-project README (don't ship template-authoring docs) ------------
$projectReadme = @"
# $Name

Bug bounty project. **This folder IS project ``$Slug``.** Do not confuse it with any other project under ``projects\``.

- Identity: ``AGENTS.md``, ``PROJECT.md``, ``project.json`` (slug ``$Slug``).
- Scope source of truth: ``scope\program-brief.md``, ``scope\in-scope.txt``, ``scope\out-of-scope.txt``.
- Layout + rules for agents: ``AGENTS.md``. Workspace-wide rules: ``D:\Bug Bounty\AGENTS.md``. Burp: ``D:\Bug Bounty\BURP-MCP.md`` + ``burp\``.
- Secrets in ``secrets\`` (gitignored); never commit. Evidence redacted. Findings ``findings\``, reports ``reports\``.

Scaffolded from ``projects\_template`` on $created.
"@
[System.IO.File]::WriteAllText((Join-Path $Target "README.md"), $projectReadme)

# --- report ------------------------------------------------------------------
Write-Output ""
Write-Output "Created project: $Target"
Write-Output "  slug:     $Slug"
Write-Output "  name:     $Name"
Write-Output "  platform: $(if ($Platform) { $Platform } else { '(unset)' })"
Write-Output "  url:      $(if ($ProgramUrl) { $ProgramUrl } else { '(unset)' })"
Write-Output ""
Write-Output "Next steps:"
Write-Output "  1. Snapshot real policy into scope\program-brief.md; fill scope\in-scope.txt / scope\out-of-scope.txt (record source URL + date)."
Write-Output "  2. Fill PROJECT.md; add aliases in project.json."
Write-Output "  3. Add the project to the index table in projects\README.md."
Write-Output "  4. Put test-account credentials in secrets\ (gitignored); never commit."
Write-Output "  5. Point Burp at burp\$Slug.burp."
Write-Output "  6. Verify no {{TOKENS}} remain: Get-ChildItem -Recurse -File `"$Target`" | Select-String -Pattern '\{\{[A-Z_]+\}\}'"
