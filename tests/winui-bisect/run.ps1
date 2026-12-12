param(
  [string]$Tag = "run",
  [int]$Runs = 5,
  [int]$WaitMs = 5000,
  [string]$Swap = "",
  [int]$Mask = -1,
  [string]$Marker = "[cpp] UI ready"
)
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$cppDir = "$root\cpp"
$exe = "$cppDir\cpp-mixed.exe"

if ($Mask -ge 0) { $env:SWAP_MASK = "$Mask" } else { Remove-Item Env:SWAP_MASK -ErrorAction SilentlyContinue }
if ($Swap) { $env:SWAP_DEFINE = "SWAP_$Swap" } else { Remove-Item Env:SWAP_DEFINE -ErrorAction SilentlyContinue }

Push-Location "$root\zigdll"
& zig build 2>&1 | Out-File "$root\build-zig-$Tag.txt"
if ($LASTEXITCODE -ne 0) { Write-Output "ZIG_BUILD_FAIL"; Pop-Location; exit 2 }
Pop-Location

Push-Location $cppDir
cmd /c build.bat 2>&1 | Out-File "$root\build-cpp-$Tag.txt"
if ($LASTEXITCODE -ne 0) { Write-Output "CPP_BUILD_FAIL"; Get-Content "$root\build-cpp-$Tag.txt" | Select-Object -Last 10; Pop-Location; exit 3 }
Pop-Location

$crashes = 0
$marked = 0
$rows = @()
for ($i = 1; $i -le $Runs; $i++) {
  $log = "$root\log-$Tag-$i.txt"
  Remove-Item $log -ErrorAction SilentlyContinue
  $p = Start-Process -FilePath $exe -WorkingDirectory $cppDir -PassThru -RedirectStandardError $log
  Start-Sleep -Milliseconds $WaitMs
  $q = Get-Process -Id $p.Id -ErrorAction SilentlyContinue
  $alive = [bool]$q
  $txt = Get-Content $log -Raw -ErrorAction SilentlyContinue
  $hasMark = $txt -match [regex]::Escape($Marker)
  $hasSeg = $txt -match "Segmentation fault"
  if (-not $alive) { $crashes++ }
  if ($hasMark) { $marked++ }
  $rows += "run$i pid=$($p.Id) alive=$alive marked=$hasMark seg=$hasSeg"
  if ($q) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
}
$summary = "TAG=$Tag CRASH=$crashes/$Runs MARKED=$marked/$Runs"
$rows | ForEach-Object { Write-Output $_ }
Write-Output $summary
$rows + $summary | Out-File "$root\result-$Tag.txt"
