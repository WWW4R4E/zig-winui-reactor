$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$cppDir = "$root\cpp"
$outDir = "$root\variants"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

$variants = @(
  @{ n = "base";      m = 0 },
  @{ n = "apartment"; m = 1 },
  @{ n = "resources"; m = 2 },
  @{ n = "window";    m = 4 },
  @{ n = "panel_act"; m = 8 },
  @{ n = "button";    m = 16 },
  @{ n = "btn_content"; m = 32 },
  @{ n = "append";    m = 64 },
  @{ n = "content";   m = 128 },
  @{ n = "activate";  m = 256 },
  @{ n = "halfA";     m = 31 },
  @{ n = "halfB";     m = 480 },
  @{ n = "all";       m = 511 }
)

$manifest = @()
foreach ($v in $variants) {
  $env:SWAP_MASK = "$($v.m)"
  Remove-Item Env:SWAP_DEFINE -ErrorAction SilentlyContinue
  Push-Location $cppDir
  $b = cmd /c build.bat 2>&1 | Out-String
  if ($LASTEXITCODE -ne 0 -or $b -notmatch "BUILD OK") {
    Write-Output "BUILD_FAIL $($v.n) mask=$($v.m)"
    $b.Split("`n") | Select-Object -Last 8
    Pop-Location
    exit 2
  }
  Pop-Location
  Copy-Item "$cppDir\cpp-mixed.exe" "$outDir\$($v.n).exe" -Force
  $manifest += "$($v.n) mask=$($v.m)"
}
Copy-Item "$cppDir\zig_swaps.dll" "$outDir\zig_swaps.dll" -Force
Copy-Item "$cppDir\Microsoft.WindowsAppRuntime.Bootstrap.dll" "$outDir\Microsoft.WindowsAppRuntime.Bootstrap.dll" -Force
$manifest | Out-File "$outDir\manifest.txt"
$manifest | ForEach-Object { Write-Output $_ }
Write-Output "VARIANTS_READY $($variants.Count)"
