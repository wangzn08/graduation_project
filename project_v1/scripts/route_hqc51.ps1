param(
    [ValidateSet('baseline','stream','overlap','writelocal','handoff','handoffretire','rmpeak','wrapdecode','splitcapture','bitmaplocal','bitmapfast','bitmapmask','rephase','tailcarry','rawhigh','rephaseretire','ablation_control','ablation_mul','ablation_decode','ablation_joint','ablation_joint_lowpipe','ablation_joint_public_r2')][string]$Variant='overlap',
    [ValidateRange(4,100)][double]$PeriodNs=(1000.0/175.0),
    [ValidatePattern('^[a-z0-9_]+$')][string]$RunTag='target175'
)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$design=Join-Path $root "reports/thesis_v51/vivado_$Variant"
if (!(Test-Path (Join-Path $design 'post_synth.dcp'))) { throw "Synthesize the $Variant variant first" }
$out=Join-Path $design "route_$RunTag"
New-Item -ItemType Directory -Force $out | Out-Null
$settings=@{
    HQC_ROUTE_V51_VARIANT=$Variant
    HQC_ROUTE_PERIOD=$PeriodNs.ToString('G17',[Globalization.CultureInfo]::InvariantCulture)
    HQC_ROUTE_TAG=$RunTag
    HQC_ROUTE_FROM=$null
}
$previous=@{}
Push-Location $root
try {
    foreach ($key in $settings.Keys) {
        $previous[$key]=[Environment]::GetEnvironmentVariable($key)
        [Environment]::SetEnvironmentVariable($key,$settings[$key])
    }
    & E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source scripts/route_l8_window.tcl `
        -log "$out/implementation.log" -journal "$out/implementation.jou"
    if ($LASTEXITCODE) { throw "$Variant implementation failed" }
    Get-Content (Join-Path $out 'route_gate.txt')
} finally {
    foreach ($key in $previous.Keys) { [Environment]::SetEnvironmentVariable($key,$previous[$key]) }
    Pop-Location
}
