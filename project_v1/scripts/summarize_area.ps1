param(
    [string]$HierarchyReport = (Join-Path $PSScriptRoot '..\reports\post_synth_hierarchy.rpt'),
    [string]$UtilizationReport = (Join-Path $PSScriptRoot '..\reports\post_synth_utilization.rpt')
)

$ErrorActionPreference = 'Stop'
foreach ($path in @($HierarchyReport, $UtilizationReport)) {
    if (-not (Test-Path $path)) { throw "Missing report: $path" }
}

$hierarchy = Get-Content $HierarchyReport -Raw
$utilization = Get-Content $UtilizationReport -Raw

function Read-Row([string]$instance) {
    $escaped = [regex]::Escape($instance)
    $match = [regex]::Match(
        $hierarchy,
        "(?m)^\|\s+$escaped\s+\|[^|]*\|\s+(\d+)\s+\|\s+(\d+)\s+\|\s+(\d+)\s+\|\s+(\d+)\s+\|\s+(\d+)\s+\|\s+(\d+)\s+\|\s+(\d+)\s+\|\s+(\d+)\s+\|"
    )
    if (-not $match.Success) { throw "Unable to find hierarchy row: $instance" }
    [pscustomobject]@{
        Instance = $instance
        LUT      = [int]$match.Groups[1].Value
        LogicLUT = [int]$match.Groups[2].Value
        LUTRAM   = [int]$match.Groups[3].Value
        SRL      = [int]$match.Groups[4].Value
        FF       = [int]$match.Groups[5].Value
        RAMB36   = [int]$match.Groups[6].Value
        RAMB18   = [int]$match.Groups[7].Value
        DSP      = [int]$match.Groups[8].Value
    }
}

$total = [regex]::Match($utilization, '(?m)^\| Slice LUTs\*?\s+\|\s+(\d+)')
if (-not $total.Success) { throw 'Unable to parse total Slice LUTs' }

@(
    Read-Row 'hqc_kem_top'
    Read-Row 'u_fast_core'
    Read-Row 'u_seq'
    Read-Row 'u_sponge'
    Read-Row 'u_sampler'
    Read-Row 'u_mem'
    Read-Row 'u_mul'
    Read-Row 'u_codec'
) | Format-Table -AutoSize

"TOTAL_SLICE_LUTS=$($total.Groups[1].Value)"
"PREVIOUS_SYNTH_BASELINE_SLICE_LUTS=34344"
"SYNTH_BASELINE_LUT_DELTA=$([int]$total.Groups[1].Value - 34344)"
