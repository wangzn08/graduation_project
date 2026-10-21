param(
    [ValidateSet('window','window_range_fo','window_range_fo_shared','window_range_fo_fresh_control','window_range_fo_shared_rsconst','window_range_fo_shared_fresh_rs_control','window_range_fo_shared_rsconst_vector','window_range_fo_shared_rsconst_fresh_vector_control','window_range_fo_shared_rsconst_vector_overlap','window_range_fo_shared_rsconst_vector_fresh_overlap_control','window_range_fo_shared_rsconst_vector_bitmap','window_range_fo_shared_rsconst_vector_fresh_bitmap_control')][string]$Variant = 'window',
    [ValidateRange(4,100)][double]$PeriodNs = 6.667,
    [ValidatePattern('^[a-z0-9_]*$')][string]$RunTag = ''
)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$env:PROCESSOR_ARCHITECTURE = 'AMD64'
$env:HQC_ROUTE_VARIANT = $Variant
$env:HQC_ROUTE_PERIOD = $PeriodNs.ToString([Globalization.CultureInfo]::InvariantCulture)
$env:HQC_ROUTE_TAG = $RunTag
$reports = Join-Path $root "reports/l8_window/kem_$Variant"
if ($RunTag) { $reports = Join-Path $reports "route_$RunTag" }
New-Item -ItemType Directory -Force $reports | Out-Null
Push-Location $root
try {
    & 'E:/vivado/Vivado/2022.2/bin/vivado.bat' -mode batch `
        -source scripts/route_l8_window.tcl `
        -log "$reports/implementation.log" `
        -journal "$reports/implementation.jou"
    if ($LASTEXITCODE -ne 0) { throw 'Window implementation failed' }
} finally { Pop-Location }
