# Runs every test of tigr_android_lpd from a clean checkout.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai PATH]
# The on-disk test needs tigr_fs and tigr_win32; they are installed into a scratch project.
param([string]$Daomai = 'daomai')
$root = Split-Path $PSScriptRoot -Parent
$out = Join-Path $root ('work\tests-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $out | Out-Null
$failed = 0

# In-memory API: runs in the interpreter.
foreach ($t in @('smoke.tg', 'test_lpd.tg')) {
    & $Daomai run --path $root (Join-Path $PSScriptRoot $t)
    if ($LASTEXITCODE -ne 0) { Write-Host "FAILED $t"; $failed++ }
}

# On-disk API: needs the file system module and a native build.
Push-Location $out
try {
    & $Daomai install tigr_fs-0.2.2
    & $Daomai install tigr_win32-0.2.2
    if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED installing dependencies'; $failed++ }
    else {
        $exe = Join-Path $out 'test_files.exe'
        & $Daomai build (Join-Path $PSScriptRoot 'test_files.tg') --path $root --path (Join-Path $out 'modules\tigr_fs') --path (Join-Path $out 'modules\tigr_win32') --target=windows -o $exe
        if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED test_files (build)'; $failed++ }
        else {
            & $exe
            if ($LASTEXITCODE -ne 0) { Write-Host "FAILED test_files (exit $LASTEXITCODE)"; $failed++ }
        }
    }
} finally { Pop-Location }

Remove-Item -Recurse -Force $out
if ($failed -gt 0) { Write-Host "FAILED: $failed step(s)"; exit 1 }
Write-Host 'ALL TEST FILES PASSED'
exit 0
