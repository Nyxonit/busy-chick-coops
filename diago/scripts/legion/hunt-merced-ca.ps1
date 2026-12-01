# Hunt one sticky Legion exit that ipinfo says is Merced, California.
# City in the username is a request, not a lock. Only use the BOTTOM line.
# Linken Sphere line is host:port:username:password
# 407 = Legion rejected the order. Don't loop until test-one-line.ps1 works.
$root = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$envFile = @(
  (Join-Path $root "legion.env.ps1"),
  "C:\Users\nyxon\Projects\CarDiagAI\scripts\legion\legion.env.ps1"
) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $envFile) {
  Write-Host "legion.env.ps1 was not next to this script or in the CarDiagAI legion folder."
  exit 1
}
. $envFile
if (-not $LegionOrder -or -not $LegionPass -or -not $LegionHost -or -not $LegionPort) {
  Write-Host "legion.env.ps1 needs LegionHost, LegionPort, LegionOrder, and LegionPass."
  exit 1
}

$tries = 100
$found = $null
foreach ($n in 1..$tries) {
  $s = -join ((97..122) + (48..57) | Get-Random -Count 10 | ForEach-Object { [char]$_ })
  $user = "${LegionOrder}_country-US_state-california_city-merced_session-${s}_sesstime-1440"
  $raw = & curl.exe -sS -m 30 --proxy "http://${LegionHost}:${LegionPort}" --proxy-user "${user}:${LegionPass}" --proxy-basic "https://ipinfo.io/json" 2>&1 | Out-String
  $raw = $raw.Trim()
  if (-not $raw) {
    Write-Host "$n session $s : no response"
    continue
  }
  if ($raw -match '407') {
    Write-Host "407 from Legion. Stop. Run .\test-one-line.ps1 and fix the order, password, or whitelist."
    exit 1
  }
  try { $j = $raw | ConvertFrom-Json } catch {
    Write-Host "$n session $s : $raw"
    continue
  }
  Write-Host "$n session $s : $($j.city), $($j.region), $($j.postal), $($j.country)"
  if ($j.city -eq "Merced" -and $j.region -eq "California") {
    $found = "${LegionHost}:${LegionPort}:${user}:${LegionPass}"
    break
  }
}

Write-Host ""
if ($found) {
  Write-Host "=== Merced, California (good for 24h) ==="
  Write-Host $found
  try { Set-Clipboard -Value $found } catch {}
} else {
  Write-Host "=== no Merced, California in $tries tries ==="
  exit 1
}
