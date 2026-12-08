# ============================================================
#  auto-deploy.ps1  —  Watch & auto-push to trigger CI/CD
#  Usage:  .\auto-deploy.ps1
#  Stop:   Ctrl+C
# ============================================================

$ProjectRoot = $PSScriptRoot
$Branch      = "main"
$DebounceMs  = 8000   # wait 8s of silence before committing

# Directories/extensions to ignore
$IgnoreDirs  = @('.git', 'node_modules', '.vs', '.obsidian', 'logs', '__pycache__')
$IgnoreExts  = @('.tmp', '.log', '.lock', '.bak', '.pyc')

# ── helpers ──────────────────────────────────────────────────
function Write-Status {
    param([string]$Msg, [string]$Color = 'Cyan')
    $time = Get-Date -Format 'HH:mm:ss'
    Write-Host "[$time] $Msg" -ForegroundColor $Color
}

function Should-Ignore([string]$Path) {
    foreach ($d in $IgnoreDirs) {
        if ($Path -like "*\$d\*" -or $Path -like "*/$d/*") { return $true }
    }
    $ext = [System.IO.Path]::GetExtension($Path).ToLower()
    return $IgnoreExts -contains $ext
}

function Get-CommitMessage {
    # Summarise what changed for the commit message
    $status = git -C $ProjectRoot status --short 2>$null
    $lines  = ($status -split "`n" | Where-Object { $_ -match '\S' }).Count
    $ts     = Get-Date -Format 'yyyy-MM-dd HH:mm'
    return "auto: $lines file(s) changed [$ts]"
}

function Push-Changes {
    Write-Status "Staging changes..." 'Yellow'
    git -C $ProjectRoot add -A 2>&1 | Out-Null

    $dirty = git -C $ProjectRoot status --short 2>$null
    if (-not $dirty) {
        Write-Status "Nothing new to commit." 'DarkGray'
        return
    }

    $msg = Get-CommitMessage
    Write-Status "Committing: $msg" 'Yellow'
    git -C $ProjectRoot commit -m $msg 2>&1 | Out-Null

    Write-Status "Pushing to origin/$Branch..." 'Yellow'
    $result = git -C $ProjectRoot push origin $Branch 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Status "Pushed. GitHub Actions is deploying now." 'Green'
        Write-Status "Track: https://github.com/Garungsau/QLBA/actions" 'DarkGray'
    } else {
        Write-Status "Push failed: $result" 'Red'
    }
}

# ── setup watcher ─────────────────────────────────────────────
$watcher                  = New-Object System.IO.FileSystemWatcher
$watcher.Path             = $ProjectRoot
$watcher.IncludeSubdirectories = $true
$watcher.NotifyFilter     = [System.IO.NotifyFilters]::LastWrite -bor
                            [System.IO.NotifyFilters]::FileName  -bor
                            [System.IO.NotifyFilters]::DirectoryName
$watcher.EnableRaisingEvents = $true

$timer         = New-Object System.Timers.Timer
$timer.Interval = $DebounceMs
$timer.AutoReset = $false

# Debounce: reset timer on every file change, push only when timer fires
$onChange = {
    param($source, $e)
    if (Should-Ignore $e.FullPath) { return }
    $timer.Stop()
    $timer.Start()
}

$onTimer = {
    $timer.Stop()
    Push-Changes
}

Register-ObjectEvent $watcher 'Changed' -Action $onChange | Out-Null
Register-ObjectEvent $watcher 'Created' -Action $onChange | Out-Null
Register-ObjectEvent $watcher 'Deleted' -Action $onChange | Out-Null
Register-ObjectEvent $watcher 'Renamed' -Action $onChange | Out-Null
Register-ObjectEvent $timer   'Elapsed' -Action $onTimer  | Out-Null

# ── run ──────────────────────────────────────────────────────
Write-Host ""
Write-Host "  AUTO-DEPLOY ACTIVE" -ForegroundColor Green
Write-Host "  Watching: $ProjectRoot" -ForegroundColor DarkGray
Write-Host "  Branch  : $Branch" -ForegroundColor DarkGray
Write-Host "  Debounce: ${DebounceMs}ms of silence → commit + push" -ForegroundColor DarkGray
Write-Host "  Press Ctrl+C to stop." -ForegroundColor DarkGray
Write-Host ""

try {
    while ($true) { Start-Sleep -Seconds 1 }
} finally {
    $watcher.EnableRaisingEvents = $false
    $watcher.Dispose()
    $timer.Dispose()
    Get-EventSubscriber | Unregister-Event
    Write-Status "Watcher stopped." 'DarkGray'
}
