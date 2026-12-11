# Tails the newest OpenCode background shell log, so you can watch
# long builds / downloads live without asking the agent.
#
# Usage (from the repo root):
#   powershell -ExecutionPolicy Bypass -File tools\watch-progress.ps1

$shellDir = Join-Path $env:USERPROFILE '.local\share\opencode\shell'

$latest = Get-ChildItem $shellDir -Recurse -Filter '*.out' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if (-not $latest) {
    Write-Host 'No background shell logs found yet.'
    exit 0
}

Write-Host "Watching: $($latest.FullName)"
Write-Host 'Press Ctrl+C to stop watching (this does not stop the build).'
Write-Host ''
Get-Content $latest.FullName -Tail 20 -Wait
