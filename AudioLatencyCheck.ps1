<# 
    Script: AudioLatencyCheck.ps1
    Purpose: Diagnose and tune Windows 11 system for real-time audio stability
    Author: Darel Johnson
#>

Write-Host "=== Real-Time Audio Latency Diagnostic ===" -ForegroundColor Cyan

# 1. Check Current Power Plan
$currentPlan = (powercfg /getactivescheme)
Write-Host "`n[Power Plan]" -ForegroundColor Yellow
Write-Host "Active plan: $currentPlan"
if ($currentPlan -notmatch "High performance") {
    Write-Host "⚠️ Not using High Performance plan. Switching..." -ForegroundColor Red
    powercfg -setactive SCHEME_MIN
    Write-Host "✅ High Performance plan enabled." -ForegroundColor Green
} else {
    Write-Host "✅ Already on High Performance plan." -ForegroundColor Green
}

# 2. Check CPU Throttling Settings
Write-Host "`n[CPU Throttling]" -ForegroundColor Yellow

# Get current power scheme GUID
$currentScheme = (powercfg /getactivescheme) -replace '^.*GUID:\s+(\S+)\s+.*$','$1'

# Query processor settings using powercfg
$minProcOutput = (powercfg /query $currentScheme SUB_PROCESSOR PROCTHROTTLEMIN) -join "`n"
$maxProcOutput = (powercfg /query $currentScheme SUB_PROCESSOR PROCTHROTTLEMAX) -join "`n"

# Extract values (they're in hex, convert to decimal)
$minProc = if ($minProcOutput -match 'Current AC Power Setting Index:\s+0x([0-9a-fA-F]+)') {
    [Convert]::ToInt32($matches[1], 16)
} else { 0 }

$maxProc = if ($maxProcOutput -match 'Current AC Power Setting Index:\s+0x([0-9a-fA-F]+)') {
    [Convert]::ToInt32($matches[1], 16)
} else { 100 }

Write-Host "Minimum processor state: $minProc%"
Write-Host "Maximum processor state: $maxProc%"

if ($minProc -lt 100) {
    Write-Host "⚠️ CPU may be throttling. Setting min processor state to 100%..." -ForegroundColor Red
    powercfg /setacvalueindex $currentScheme SUB_PROCESSOR PROCTHROTTLEMIN 100
    powercfg /setactive $currentScheme
    Write-Host "✅ CPU throttling disabled." -ForegroundColor Green
} else {
    Write-Host "✅ CPU minimum state already at 100%." -ForegroundColor Green
}

# 3. Check Driver Versions (Keyboard, Audio, GPU)
Write-Host "`n[Driver Versions]" -ForegroundColor Yellow
$drivers = Get-WmiObject Win32_PnPSignedDriver | 
           Where-Object { $_.DeviceName -match "Keyboard|Audio|NVIDIA|Intel" } |
           Select DeviceName, DriverVersion, Manufacturer

$drivers | Format-Table -AutoSize

Write-Host "⚠️ If versions look outdated, update via Lenovo Vantage or manufacturer site." -ForegroundColor Red

# 4. Check for Hard Pagefault Sources
Write-Host "`n[Pagefault Sources]" -ForegroundColor Yellow
Get-Process | Sort-Object -Property PageFileUsage -Descending | 
    Select-Object -First 10 Id, ProcessName, PageFileUsage | Format-Table -AutoSize

Write-Host "⚠️ Processes with high pagefile usage may cause audio dropouts. Close unnecessary apps." -ForegroundColor Red

# 5. Summary
Write-Host "`n=== Diagnostic Complete ===" -ForegroundColor Cyan
Write-Host "Recommended next steps:"
Write-Host " - Ensure BIOS is updated (Lenovo support site)."
Write-Host " - Update drivers flagged above."
Write-Host " - Re-run LatencyMon after applying changes."