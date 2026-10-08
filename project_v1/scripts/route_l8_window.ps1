param([ValidateSet('window','window_range_fo')][string]$Variant = 'window')
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$env:PROCESSOR_ARCHITECTURE = 'AMD64'
$env:HQC_ROUTE_VARIANT = $Variant
$reports = Join-Path $root "reports/l8_window/kem_$Variant"
Push-Location $root
try {
    & 'E:/vivado/Vivado/2022.2/bin/vivado.bat' -mode batch `
        -source scripts/route_l8_window.tcl `
        -log "$reports/implementation.log" `
        -journal "$reports/implementation.jou"
    if ($LASTEXITCODE -ne 0) { throw 'Window implementation failed' }
} finally { Pop-Location }
