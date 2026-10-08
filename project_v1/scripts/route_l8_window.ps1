$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$env:PROCESSOR_ARCHITECTURE = 'AMD64'
Push-Location $root
try {
    & 'E:/vivado/Vivado/2022.2/bin/vivado.bat' -mode batch `
        -source scripts/route_l8_window.tcl `
        -log reports/l8_window/kem_window/implementation.log `
        -journal reports/l8_window/kem_window/implementation.jou
    if ($LASTEXITCODE -ne 0) { throw 'Window implementation failed' }
} finally { Pop-Location }
