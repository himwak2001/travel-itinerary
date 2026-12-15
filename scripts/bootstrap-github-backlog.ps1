<#
.SYNOPSIS
  Creates Milestones, Labels, and all 60 ordered Jira-style Issues (VOY-001..VOY-060)
  from docs/BACKLOG.md on your GitHub repository using the free GitHub CLI (`gh`).

.PREREQUISITES
  1. Install GitHub CLI: winget install GitHub.cli
  2. Authenticate: gh auth login
  3. Initialize git & push to your GitHub repo (`git remote add origin <url>`)

.EXAMPLE
  .\scripts\bootstrap-github-backlog.ps1
#>

param(
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

if (-not $DryRun) {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
        Write-Error "GitHub CLI ('gh') is not installed. Run: winget install GitHub.cli"
    }

    $repo = (gh repo view --json nameWithOwner -q .nameWithOwner) 2>$null
    if (-not $repo) {
        Write-Error "Not connected to a GitHub repository. Initialize git, add 'origin', and push first."
    }

    Write-Host "Bootstrapping backlog on GitHub repo: $repo" -ForegroundColor Cyan
} else {
    Write-Host "Running in DryRun mode (parsing docs/BACKLOG.md only)..." -ForegroundColor Yellow
}

# 1. Create Labels (100% Free)
$labels = @(
    @{ name = "phase:0-foundation"; color = "0e8a16"; desc = "Phase 0: Repo & CI/CD" },
    @{ name = "phase:1-mvp"; color = "1d76db"; desc = "Phase 1: Door-to-Door Core MVP" },
    @{ name = "phase:2-vibe"; color = "5319e7"; desc = "Phase 2: Travel Vibe & Collaboration" },
    @{ name = "phase:3-smart"; color = "fbca04"; desc = "Phase 3: Smart Engine & Budget" },
    @{ name = "phase:4-offline"; color = "d93f0b"; desc = "Phase 4: Offline PWA & Hardening" },
    @{ name = "area:backend"; color = "c2e0c6"; desc = "Spring Boot / PostgreSQL" },
    @{ name = "area:frontend"; color = "bfdadc"; desc = "React / TypeScript / MapLibre" },
    @{ name = "area:fullstack"; color = "d4c5f9"; desc = "Frontend + Backend slice" },
    @{ name = "area:cicd"; color = "fef2c0"; desc = "GitHub Actions / Pipelines" },
    @{ name = "area:infra"; color = "ededed"; desc = "Docker / Hosting / Config" },
    @{ name = "area:qa"; color = "f9d0c4"; desc = "E2E / Performance QA" },
    @{ name = "area:security"; color = "b60205"; desc = "Security / Rate Limiting" },
    @{ name = "points:1"; color = "e4e669"; desc = "1 Story Point (~1-2h)" },
    @{ name = "points:2"; color = "e4e669"; desc = "2 Story Points (~2.5-3.5h)" },
    @{ name = "points:3"; color = "e4e669"; desc = "3 Story Points (~4-5h)" },
    @{ name = "status:open"; color = "cfd3d7"; desc = "Backlog / Open" },
    @{ name = "status:ready"; color = "0e8a16"; desc = "Groomed & Ready for Dev" }
)

if (-not $DryRun) {
    foreach ($l in $labels) {
        gh label create $l.name --color $l.color --description $l.desc --force | Out-Null
    }
    Write-Host "Labels synced." -ForegroundColor Green
}

# 2. Create Milestones for Phases
$milestones = @(
    "Phase 0 - Foundation & CI/CD (v0.1.0-alpha)",
    "Phase 1 - Core Door-to-Door MVP (v1.0.0)",
    "Phase 2 - Immersive Vibe & Collab (v1.1.0)",
    "Phase 3 - Smart Engine & Budget (v1.2.0)",
    "Phase 4 - Offline Pass & Hardening (v2.0.0)"
)

$milestoneMap = @{}
if (-not $DryRun) {
    $existingMilestones = gh api "repos/$repo/milestones?state=all&per_page=100" | ConvertFrom-Json
    foreach ($em in $existingMilestones) {
        $milestoneMap[$em.title] = [int]$em.number
    }
    foreach ($m in $milestones) {
        if ($milestoneMap.ContainsKey($m)) {
            continue
        }
        $createdMs = gh api "repos/$repo/milestones" -f title="$m" | ConvertFrom-Json
        $milestoneMap[$m] = [int]$createdMs.number
    }
    Write-Host "Milestones synced." -ForegroundColor Green
}

# 3. Parse docs/BACKLOG.md and create Issues in order if not already present
$existingTitles = if ($DryRun) { @() } else { gh issue list --state all --limit 200 --json title -q ".[].title" }
$lines = Get-Content -Path "$PSScriptRoot\..\docs\BACKLOG.md" -Encoding UTF8
$tickets = @()
$current = $null

foreach ($line in $lines) {
    if ($line -match '^#### `(VOY-\d+)`\s+[\u2014-]\s+(.+)$') {
        if ($current) { $tickets += $current }
        $current = @{
            Id = $Matches[1]
            Title = $Matches[2].Trim()
            BodyLines = @()
        }
    }
    elseif ($line -match '^### ') {
        if ($current) {
            $tickets += $current
            $current = $null
        }
    }
    elseif ($current) {
        $current.BodyLines += $line
    }
}
if ($current) { $tickets += $current }

if ($tickets.Count -eq 0) {
    Write-Error "Parsed 0 tickets from docs/BACKLOG.md. Aborting."
}

$tempJsonFile = [System.IO.Path]::GetTempFileName()
try {
    foreach ($t in $tickets) {
        $id = $t.Id
        $shortTitle = $t.Title
        $body = ($t.BodyLines -join "`n").Trim()
        $fullTitle = "[$id] $shortTitle"

        if ($existingTitles -contains $fullTitle) {
            Write-Host "Skipping existing: $fullTitle" -ForegroundColor DarkGray
            continue
        }

        $issueLabels = @("status:open")
        if ($body -match "Phase 0") { $issueLabels += "phase:0-foundation"; $ms = $milestones[0] }
        elseif ($body -match "Phase 1") { $issueLabels += "phase:1-mvp"; $ms = $milestones[1] }
        elseif ($body -match "Phase 2") { $issueLabels += "phase:2-vibe"; $ms = $milestones[2] }
        elseif ($body -match "Phase 3") { $issueLabels += "phase:3-smart"; $ms = $milestones[3] }
        else { $issueLabels += "phase:4-offline"; $ms = $milestones[4] }

        if ($body -match 'area:([a-z]+)') { $issueLabels += "area:$($Matches[1])" }
        if ($body -match 'Estimate:\*\* `(\d+) pt') { $issueLabels += "points:$($Matches[1])" }

        if ($DryRun) {
            Write-Host "[DRY-RUN] $fullTitle | Labels: $($issueLabels -join ', ') | Milestone: $ms" -ForegroundColor Gray
        } else {
            $payload = @{
                title     = $fullTitle
                body      = $body
                labels    = $issueLabels
                milestone = $milestoneMap[$ms]
            } | ConvertTo-Json -Depth 5

            [System.IO.File]::WriteAllText($tempJsonFile, $payload, [System.Text.UTF8Encoding]::new($false))
            gh api "repos/$repo/issues" --method POST --input $tempJsonFile | Out-Null

            if ($LASTEXITCODE -ne 0) {
                Write-Error "Failed creating issue $fullTitle"
            }
            Write-Host "Created: $fullTitle" -ForegroundColor Green
        }
    }
} finally {
    if (Test-Path $tempJsonFile) {
        Remove-Item $tempJsonFile -Force
    }
}

Write-Host "All backlog issues created! Link them to your GitHub Project (v2) board for the 6-column workflow." -ForegroundColor Cyan
