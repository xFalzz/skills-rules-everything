<#
.SYNOPSIS
  Fast unified indexer & search tool across ALL Antigravity local skill tiers:
  1. active         (%USERPROFILE%\.gemini\config\skills\ + enabled plugins)
  2. parked-skill   (%USERPROFILE%\.gemini\config\skills-parked\)
  3. parked-plugin  (%USERPROFILE%\.gemini\config\plugins\ where enabled=false)
  4. local-catalog  (%USERPROFILE%\.gemini\config\skills-catalog\ incl. 3,162+ AAS index)

.EXAMPLE
  powershell -NoProfile -File "$env:USERPROFILE\.gemini\config\find-local-skill.ps1" -Rebuild
  powershell -NoProfile -File "$env:USERPROFILE\.gemini\config\find-local-skill.ps1" "flutter responsive"
  powershell -NoProfile -File "$env:USERPROFILE\.gemini\config\find-local-skill.ps1" "prisma" -Top 10
#>
param(
  [Parameter(Position = 0)]
  [string]$Query = "",
  [int]$Top = 12,
  [switch]$Rebuild,
  [string]$Tier = ""
)

$ErrorActionPreference = "SilentlyContinue"
$cfgRoot   = Join-Path $env:USERPROFILE ".gemini\config"
$indexPath = Join-Path $cfgRoot "LOCAL_SKILLS_INDEX.json"

function Parse-SkillFrontmatter([string]$filePath) {
  $raw = Get-Content -LiteralPath $filePath -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
  if (-not $raw) { return $null }
  $name = ""
  $desc = ""
  if ($raw -match "(?s)^---\r?\n(.*?)\r?\n---") {
    $fm = $Matches[1]
    if ($fm -match "(?m)^name:\s*[`"']?(.+?)[`"']?\s*$") { $name = $Matches[1].Trim() }
    if ($fm -match "(?ms)^description:\s*(?:>-?|[\|>])?\s*\r?\n((?:\s+.+\r?\n?)+)") {
      $desc = (($Matches[1] -split "\r?\n") | ForEach-Object { $_.Trim() }) -join " "
    } elseif ($fm -match "(?m)^description:\s*[`"']?(.+?)[`"']?\s*$") {
      $desc = $Matches[1].Trim()
    }
  }
  $desc = ($desc -replace "\s+", " ").Trim()
  if ($desc.Length -gt 220) { $desc = $desc.Substring(0, 217) + "..." }
  return @{ Name = $name; Desc = $desc }
}

function Build-Index {
  $entries = [System.Collections.Generic.List[object]]::new()
  $cfgJsonPath = Join-Path $cfgRoot "config.json"
  $cfg = if (Test-Path $cfgJsonPath) { Get-Content $cfgJsonPath -Raw | ConvertFrom-Json } else { $null }

  # 1. Active global skills
  $skillsDir = Join-Path $cfgRoot "skills"
  if (Test-Path $skillsDir) {
    Get-ChildItem -Directory $skillsDir | ForEach-Object {
      $md = Join-Path $_.FullName "SKILL.md"
      if (Test-Path $md) {
        $meta = Parse-SkillFrontmatter $md
        $entries.Add([PSCustomObject]@{
          tier   = "active"
          source = "global-skills"
          name   = if ($meta.Name) { $meta.Name } else { $_.Name }
          desc   = $meta.Desc
          path   = $md
          sparse = $false
        })
      }
    }
  }

  # 2. Parked skills
  $parkedDir = Join-Path $cfgRoot "skills-parked"
  if (Test-Path $parkedDir) {
    Get-ChildItem -Directory $parkedDir | ForEach-Object {
      $md = Join-Path $_.FullName "SKILL.md"
      if (Test-Path $md) {
        $meta = Parse-SkillFrontmatter $md
        $entries.Add([PSCustomObject]@{
          tier   = "parked-skill"
          source = "skills-parked"
          name   = if ($meta.Name) { $meta.Name } else { $_.Name }
          desc   = $meta.Desc
          path   = $md
          sparse = $false
        })
      }
    }
  }

  # 3. Plugins (active-plugin vs parked-plugin)
  $pluginsDir = Join-Path $cfgRoot "plugins"
  if (Test-Path $pluginsDir) {
    Get-ChildItem -Directory $pluginsDir | ForEach-Object {
      $pName = $_.Name
      $enabled = $true
      if ($cfg -and $cfg.plugins -and $cfg.plugins.PSObject.Properties[$pName]) {
        if ($null -ne $cfg.plugins.$pName.enabled) { $enabled = [bool]$cfg.plugins.$pName.enabled }
      }
      $tierName = if ($enabled) { "active-plugin" } else { "parked-plugin" }
      $pSkillsDir = Join-Path $_.FullName "skills"
      if (Test-Path $pSkillsDir) {
        Get-ChildItem -Recurse -Path $pSkillsDir -Filter "SKILL.md" | ForEach-Object {
          $meta = Parse-SkillFrontmatter $_.FullName
          $entries.Add([PSCustomObject]@{
            tier   = $tierName
            source = "plugin:$pName"
            name   = if ($meta.Name) { $meta.Name } else { $_.Directory.Name }
            desc   = $meta.Desc
            path   = $_.FullName
            sparse = $false
          })
        }
      }
    }
  }

  # 4. Local catalog repositories (exclude agentic-awesome-skills bulk scan; load its JSON index instead)
  $catDir = Join-Path $cfgRoot "skills-catalog"
  if (Test-Path $catDir) {
    Get-ChildItem -Directory $catDir | Where-Object { $_.Name -ne "agentic-awesome-skills" } | ForEach-Object {
      $repoName = $_.Name
      Get-ChildItem -Recurse -Path $_.FullName -Filter "SKILL.md" | ForEach-Object {
        # Skip huge Composio SaaS connector spam unless needed? Keep all, low rank via search relevance
        $meta = Parse-SkillFrontmatter $_.FullName
        $entries.Add([PSCustomObject]@{
          tier   = "local-catalog"
          source = "catalog:$repoName"
          name   = if ($meta.Name) { $meta.Name } else { $_.Directory.Name }
          desc   = $meta.Desc
          path   = $_.FullName
          sparse = $false
        })
      }
    }

    # 4b. agentic-awesome-skills JSON index (3,162+ skills, sparse on-demand checkout)
    $aasRoot = Join-Path $catDir "agentic-awesome-skills"
    $aasIdx  = Join-Path $aasRoot "skills_index.json"
    if (Test-Path $aasIdx) {
      $aasData = Get-Content $aasIdx -Raw -Encoding UTF8 | ConvertFrom-Json
      foreach ($item in $aasData) {
        $rel = ($item.path -replace "/", "\")
        $fullMd = Join-Path (Join-Path $aasRoot $rel) "SKILL.md"
        $isCheckedOut = Test-Path $fullMd
        $d = if ($item.description) { ($item.description -replace "\s+", " ").Trim() } else { "" }
        if ($d.Length -gt 220) { $d = $d.Substring(0, 217) + "..." }
        $entries.Add([PSCustomObject]@{
          tier   = "local-catalog"
          source = "catalog:agentic-awesome-skills"
          name   = $item.id
          desc   = $d
          path   = if ($isCheckedOut) { $fullMd } else { "$aasRoot|$($item.path)" }
          sparse = (-not $isCheckedOut)
        })
      }
    }
  }

  $entries | ConvertTo-Json -Depth 4 -Compress | Set-Content -Path $indexPath -Encoding UTF8
  $counts = $entries | Group-Object tier | ForEach-Object { "$($_.Name)=$($_.Count)" }
  Write-Host "Index built: $($entries.Count) total skills ($($counts -join ', ')) -> $indexPath"
}

if ($Rebuild -or -not (Test-Path $indexPath)) {
  Build-Index
  if (-not $Query) { exit 0 }
}

if (-not $Query) {
  Write-Host "Usage: find-local-skill.ps1 <keywords> [-Top 12] [-Tier active|parked-skill|parked-plugin|local-catalog] [-Rebuild]"
  exit 0
}

$data = Get-Content -LiteralPath $indexPath -Raw -Encoding UTF8 | ConvertFrom-Json
$terms = ($Query.ToLower() -split "\s+") | Where-Object { $_.Length -ge 2 }

$tierBonus = @{
  "active"        = 40
  "active-plugin" = 35
  "parked-skill"  = 30
  "parked-plugin" = 28
  "local-catalog" = 10
}

$scored = foreach ($item in $data) {
  if ($Tier -and $item.tier -ne $Tier) { continue }
  $n = if ($item.name) { $item.name.ToLower() } else { "" }
  $d = if ($item.desc) { $item.desc.ToLower() } else { "" }
  $s = if ($item.source) { $item.source.ToLower() } else { "" }
  $score = 0
  $matchedTerms = 0
  foreach ($t in $terms) {
    $hit = $false
    if ($n -eq $t) { $score += 120; $hit = $true }
    elseif ($n -like "*$t*") { $score += 65; $hit = $true }
    if ($d -like "*$t*") { $score += 25; $hit = $true }
    if ($s -like "*$t*") { $score += 15; $hit = $true }
    if ($hit) { $matchedTerms++ }
  }
  if ($matchedTerms -gt 0) {
    if ($matchedTerms -eq $terms.Count -and $terms.Count -gt 1) { $score += 50 }
    if ($item.sparse) { $score -= 5 }
    $score += $tierBonus[$item.tier]
    [PSCustomObject]@{
      Score  = $score
      Tier   = $item.tier
      Name   = $item.name
      Source = $item.source
      Sparse = $item.sparse
      Path   = $item.path
      Desc   = $item.desc
    }
  }
}

# Deduplicate by (Tier, Name) keeping highest score
$results = $scored | Sort-Object Score -Descending | Select-Object -First ($Top * 2)
$seen = @{}
$final = @()
foreach ($r in $results) {
  $key = "$($r.Tier):$($r.Name)"
  if (-not $seen.ContainsKey($key)) {
    $seen[$key] = $true
    $final += $r
    if ($final.Count -ge $Top) { break }
  }
}

if ($final.Count -eq 0) {
  Write-Host "No local skills matched '$Query'. Try broader keywords or use find-skills for skills.sh."
} else {
  foreach ($r in $final) {
    $flag = if ($r.Sparse) { " [SPARSE: git sparse-checkout add]" } else { "" }
    Write-Host "[$($r.Tier)] $($r.Name) ($($r.Source))$flag"
    Write-Host "  Path: $($r.Path)"
    if ($r.Desc) { Write-Host "  Desc: $($r.Desc)" }
  }
}
