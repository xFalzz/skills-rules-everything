<#
.SYNOPSIS
  Automated, idempotent Windows PowerShell bootstrapper for xFalzz's Google Antigravity setup kit.

.DESCRIPTION
  Installs my-essentials (12 Rules + Auto-Skill Router hook), 13 Custom Agents, 30 active skills,
  71 parked skills, find-local-skill.ps1, external plugins (antislop, agy-fast), CLI/MCP tools
  (codegraph, optional ai-memory, optional FigCraft), and all 29 local skill catalog repos.

.EXAMPLE
  # Preview what will be installed without changing anything
  .\bootstrap.ps1 -DryRun

  # Recommended full install (Core + antislop + agy-fast + codegraph + 29 catalogs)
  .\bootstrap.ps1 -IncludeCatalogs -IncludeTools

  # Everything including ai-memory background service
  .\bootstrap.ps1 -IncludeCatalogs -IncludeTools -IncludeAiMemory

  # Core files only (my-essentials, 13 agents, 30 active + 71 parked skills, search CLI)
  .\bootstrap.ps1 -CoreOnly
#>
param(
  [switch]$CoreOnly,
  [switch]$IncludeCatalogs,
  [switch]$IncludeTools,
  [switch]$IncludeAiMemory,
  [switch]$IncludeFigCraft,
  [switch]$DryRun,
  [switch]$SkipBackup
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$cfgRoot  = Join-Path $env:USERPROFILE ".gemini\config"
$stamp    = Get-Date -Format "yyyyMMdd-HHmmss"

# Default behavior if no scope flag is passed: Core + Tools + Catalogs
if (-not ($CoreOnly -or $IncludeCatalogs -or $IncludeTools -or $IncludeAiMemory -or $IncludeFigCraft)) {
  $IncludeTools    = $true
  $IncludeCatalogs = $true
}
if ($CoreOnly) {
  $IncludeCatalogs = $false
  $IncludeTools    = $false
  $IncludeAiMemory = $false
  $IncludeFigCraft = $false
}

function Step-Log([string]$msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Info-Log([string]$msg) { Write-Host "  $msg" }

Write-Host "==========================================================" -ForegroundColor Green
Write-Host "  Antigravity Portable Setup Kit — Bootstrapper (Windows)" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
Info-Log "Repo Root : $repoRoot"
Info-Log "Target    : $cfgRoot"
Info-Log "Mode      : DryRun=$DryRun | Core=True | Tools=$IncludeTools | Catalogs=$IncludeCatalogs | ai-memory=$IncludeAiMemory | FigCraft=$IncludeFigCraft"

# Step 0: Preflight
Step-Log "Step 0: Preflight checks & backups"
foreach ($cmd in @("git", "node", "npm")) {
  $found = Get-Command $cmd -ErrorAction SilentlyContinue
  if ($found) { Info-Log "$cmd OK ($($found.Source))" }
  else { Write-Warning "$cmd not found in PATH! Some steps may be skipped." }
}

if (-not $DryRun) {
  foreach ($dir in @($cfgRoot, "$cfgRoot\plugins", "$cfgRoot\agents", "$cfgRoot\skills", "$cfgRoot\skills-parked", "$cfgRoot\skills-catalog")) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
  }
  if (-not $SkipBackup) {
    foreach ($f in @("config.json", "mcp_config.json", "hooks.json")) {
      $p = Join-Path $cfgRoot $f
      if (Test-Path $p) {
        Copy-Item $p "$p.$stamp.bak" -Force
        Info-Log "Backed up $f -> $f.$stamp.bak"
      }
    }
  }
}

# Step 1: my-essentials plugin (12 Rules + Auto-Skill Router Hook)
Step-Log "Step 1: Install my-essentials plugin (12 Rules + Auto-Skill Router hook)"
$meDst = Join-Path $cfgRoot "plugins\my-essentials"
if ($DryRun) {
  Info-Log "[DryRun] Would copy config\plugins\my-essentials -> $meDst"
} else {
  if (Test-Path $meDst) { Remove-Item -Recurse -Force $meDst }
  Copy-Item -Recurse -Force (Join-Path $repoRoot "config\plugins\my-essentials") $meDst
  Info-Log "Installed my-essentials -> $meDst"
}

# Step 2: 13 Custom Agents
Step-Log "Step 2: Install 13 Custom Specialist Agents"
$agentFiles = Get-ChildItem (Join-Path $repoRoot "config\agents") -Filter "*.md"
if ($DryRun) {
  Info-Log "[DryRun] Would copy $($agentFiles.Count) custom agents -> $cfgRoot\agents"
} else {
  Copy-Item -Force (Join-Path $repoRoot "config\agents\*.md") (Join-Path $cfgRoot "agents")
  Info-Log "Installed $($agentFiles.Count) custom agents -> $cfgRoot\agents"
}

# Step 3: Active Skills, Parked Skills, and Unified Search CLI
Step-Log "Step 3: Install Active Skills, Parked Skills, and find-local-skill.ps1"
$actSrc = Join-Path $repoRoot "config\skills"
$prkSrc = Join-Path $repoRoot "config\skills-parked"
$actDirs = Get-ChildItem -Directory $actSrc
$prkDirs = Get-ChildItem -Directory $prkSrc

if ($DryRun) {
  Info-Log "[DryRun] Would install $($actDirs.Count) active skills -> $cfgRoot\skills"
  Info-Log "[DryRun] Would install $($prkDirs.Count) parked skills -> $cfgRoot\skills-parked"
  Info-Log "[DryRun] Would copy find-local-skill.ps1 -> $cfgRoot\find-local-skill.ps1"
} else {
  foreach ($d in $actDirs) {
    $dst = Join-Path "$cfgRoot\skills" $d.Name
    if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
    Copy-Item -Recurse -Force $d.FullName $dst
  }
  foreach ($d in $prkDirs) {
    $dst = Join-Path "$cfgRoot\skills-parked" $d.Name
    if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
    Copy-Item -Recurse -Force $d.FullName $dst
  }
  Copy-Item -Force (Join-Path $repoRoot "config\scripts\find-local-skill.ps1") (Join-Path $cfgRoot "find-local-skill.ps1")
  Info-Log "Installed $($actDirs.Count) active skills, $($prkDirs.Count) parked skills, and find-local-skill.ps1"
}

# Step 4: External Plugins & Core Tools (antislop, agy-fast, codegraph)
if ($IncludeTools) {
  Step-Log "Step 4: Install external plugins (antislop, agy-fast) & CodeGraph MCP"
  if ($DryRun) {
    Info-Log "[DryRun] Would clone/update antislop -> $cfgRoot\plugins\antislop"
    Info-Log "[DryRun] Would run agy-fast install.ps1"
    Info-Log "[DryRun] Would install @colbymchenry/codegraph globally & wire MCP to Antigravity"
  } else {
    # 4a. antislop
    $asDir = Join-Path $cfgRoot "plugins\antislop"
    if (Test-Path "$asDir\.git") {
      git -C $asDir pull --ff-only --quiet
      Info-Log "Updated antislop plugin"
    } else {
      if (Test-Path $asDir) { Remove-Item -Recurse -Force $asDir }
      git clone --depth 1 --quiet https://github.com/miqdadbadjuber/anti-slop.git $asDir
      Info-Log "Installed antislop plugin"
    }

    # 4b. agy-fast
    Info-Log "Installing agy-fast..."
    irm https://raw.githubusercontent.com/INK-Q/agy-fast/main/install.ps1 | iex

    # 4c. codegraph
    if (Get-Command npm -ErrorAction SilentlyContinue) {
      Info-Log "Installing @colbymchenry/codegraph..."
      npm install -g @colbymchenry/codegraph
      codegraph install --target antigravity --location global --yes
    }
  }
}

# Step 5: Optional ai-memory & FigCraft
if ($IncludeAiMemory) {
  Step-Log "Step 5a: Install ai-memory (persistent cross-agent memory)"
  if ($DryRun) {
    Info-Log "[DryRun] Would install ai-memory via official install.ps1, run setup --yes --agent antigravity-cli, and park 4 secondary skills"
  } else {
    irm https://github.com/akitaonrails/ai-memory/releases/latest/download/install.ps1 | iex
    $amExe = Join-Path $env:LOCALAPPDATA "Programs\ai-memory\ai-memory.exe"
    & $amExe setup --yes --agent antigravity-cli
    foreach ($sec in @("ai-memory-durable-pages", "ai-memory-learning-maintenance", "ai-memory-messaging", "ai-memory-routing-install")) {
      $sPath = Join-Path "$cfgRoot\skills" $sec
      $pPath = Join-Path "$cfgRoot\skills-parked" $sec
      if (Test-Path $sPath) {
        if (Test-Path $pPath) { Remove-Item -Recurse -Force $pPath }
        Move-Item -Force $sPath $pPath
      }
    }
    Info-Log "ai-memory installed & balanced (2 core active, 4 secondary parked)"
  }
}

if ($IncludeFigCraft) {
  Step-Log "Step 5b: Download latest FigCraft Windows x86_64 release"
  if ($DryRun) {
    Info-Log "[DryRun] Would download latest FigCraft Windows zip -> $cfgRoot\tools\figcraft"
  } else {
    $fcDir = Join-Path $cfgRoot "tools\figcraft"
    New-Item -ItemType Directory -Force -Path $fcDir | Out-Null
    $rels = Invoke-RestMethod -Uri "https://api.github.com/repos/storytold/figcraft/releases" -Headers @{"User-Agent"="PowerShell"}
    $asset = $rels[0].assets | Where-Object { $_.name -like "*windows-x86_64*.zip" } | Select-Object -First 1
    if ($asset) {
      $zip = Join-Path $fcDir "figcraft.zip"
      curl.exe -sSL -o $zip $asset.browser_download_url
      Expand-Archive -Path $zip -DestinationPath $fcDir -Force
      Remove-Item $zip -Force
      Info-Log "Installed FigCraft -> $fcDir"
    } else {
      Write-Warning "No Windows x86_64 zip asset found in latest FigCraft release."
    }
  }
}

# Step 6: Clone 29 Local Skill Catalog Repos
if ($IncludeCatalogs) {
  Step-Log "Step 6: Clone/update 29 local skill catalog repositories"
  $catManifest = Get-Content (Join-Path $repoRoot "manifests\catalog-repos.json") -Raw | ConvertFrom-Json
  foreach ($entry in $catManifest) {
    $dest = Join-Path "$cfgRoot\skills-catalog" $entry.folder
    if ($DryRun) {
      Info-Log "[DryRun] Would clone $($entry.url) -> $dest (sparse=$($entry.sparse))"
      continue
    }
    if (Test-Path "$dest\.git") {
      Info-Log "Exists (skip): $($entry.folder)"
      continue
    }
    if ($entry.sparse) {
      Info-Log "Sparse-cloning: $($entry.folder)..."
      git clone --depth 1 --filter=blob:none --sparse --quiet $entry.url $dest
      Push-Location $dest
      git sparse-checkout set @($entry.sparsePaths) 2>$null
      Pop-Location
    } else {
      Info-Log "Cloning: $($entry.folder)..."
      git clone --depth 1 --quiet $entry.url $dest
    }
  }
}

# Step 7: Apply Plugin Token-Budget Preferences & Rebuild Index
Step-Log "Step 7: Apply token-budget plugin preferences & rebuild LOCAL_SKILLS_INDEX.json"
$prefPath = Join-Path $repoRoot "manifests\plugin-preferences.json"
$cfgJson  = Join-Path $cfgRoot "config.json"
if ($DryRun) {
  Info-Log "[DryRun] Would disable parked plugins (if present in config.json) and rebuild LOCAL_SKILLS_INDEX.json"
} else {
  if (Test-Path $cfgJson) {
    $prefs = Get-Content $prefPath -Raw | ConvertFrom-Json
    $cfgObj = Get-Content $cfgJson -Raw | ConvertFrom-Json
    if ($cfgObj.plugins) {
      foreach ($p in $prefs.parkDisabled) {
        if ($cfgObj.plugins.PSObject.Properties[$p]) {
          $cfgObj.plugins.$p | Add-Member -NotePropertyName "enabled" -NotePropertyValue $false -Force
        }
      }
      $cfgObj | ConvertTo-Json -Depth 10 | Set-Content -Path $cfgJson -Encoding UTF8
      Info-Log "Applied plugin token-budget preferences in config.json"
    }
  }
  powershell -NoProfile -File (Join-Path $cfgRoot "find-local-skill.ps1") -Rebuild
}

Write-Host "`n==========================================================" -ForegroundColor Green
Write-Host "  Bootstrap Complete! Restart Antigravity to activate all" -ForegroundColor Green
Write-Host "  rules, hooks, 13 custom agents, skills, and MCP servers." -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
