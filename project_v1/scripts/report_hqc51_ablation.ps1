param(
    [ValidateRange(1,100)][int]$Cases = 100,
    [ValidatePattern('^[a-z0-9_]+$')][string]$RouteTag = 'target175'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$reports = Join-Path $root 'reports/thesis_v51'
$controlDefines = $null
$revision = $null
$period = $null
$controlLut = $null
$controlDecaps = $null
$rows = foreach ($role in 'control','mul','decode','joint') {
    $variant = "ablation_$role"
    $synth = Join-Path $reports "vivado_$variant"
    $config = ConvertFrom-StringData (Get-Content -Raw -LiteralPath (Join-Path $synth 'configuration.txt'))
    $defines = @($config.DEFINES -split '\s+')
    if ($role -eq 'control') {
        $controlDefines = $defines
        $revision = $config.REVISION
        foreach ($required in 'HQC51_EARLY_REJECT_HASH','HQC_DECODE_LOCAL_PREFIX','HQC_BITMAP_LOOKAHEAD') {
            if ($required -notin $controlDefines) { throw "Missing common ablation factor $required" }
        }
        if ('HQC_MUL_PHYSICAL_REPHASE' -in $controlDefines -or 'HQC_DECODE_ROOT_GRID' -in $controlDefines) {
            throw 'Control contains a treatment factor'
        }
    }
    $expected = @($controlDefines)
    if ($role -in 'mul','joint') { $expected += 'HQC_MUL_PHYSICAL_REPHASE' }
    if ($role -in 'decode','joint') { $expected += 'HQC_DECODE_ROOT_GRID' }
    if ($revision -ne $config.REVISION -or (Compare-Object $expected $defines -CaseSensitive)) {
        throw "Unexpected source or treatment factors in $variant"
    }
    $point = & (Join-Path $PSScriptRoot 'check_hqc51_thesis_point.ps1') -Variant $variant -Cases $Cases -RouteTag $RouteTag -ReportOnly |
        ConvertFrom-Json
    if ($role -eq 'control') {
        $period = $point.PeriodNs
        $controlLut = $point.Lut
        $controlDecaps = $point.DecapsMax
    }
    if ($point.PeriodNs -ne $period) { throw "Clock mismatch in $variant" }
    $hierarchy = Get-Content -Raw -LiteralPath (Join-Path $synth "route_$RouteTag/hierarchy_route.rpt")
    $mul = [regex]::Match($hierarchy, '(?m)^\|\s+u_mul\s*\|\s*hqc_sparse_mul_b128_l8\s*\|\s*(\d+)')
    if (!$mul.Success) { throw "Missing multiplier hierarchy in $variant" }
    $codec = [regex]::Match($hierarchy, '(?m)^\|\s+u_codec\s*\|[^|]+\|\s*(\d+)')
    if (!$codec.Success) { throw "Missing codec hierarchy in $variant" }
    $point | Add-Member -NotePropertyMembers @{
        MultiplierLut = [int]$mul.Groups[1].Value
        CodecLutIncludingEncoder = [int]$codec.Groups[1].Value
        LutDelta = $point.Lut - $controlLut
        DecapsClockDelta = $point.DecapsMax - $controlDecaps
        SynthesisWorktreeDirty = [bool][int]$config.DIRTY
    }
    $point
}
[pscustomobject]@{
    Revision = $revision
    CasesPerOperation = $Cases
    Points = @($rows)
    LutInteraction = $rows[3].Lut - $rows[2].Lut - $rows[1].Lut + $rows[0].Lut
    DecapsClockInteraction = $rows[3].DecapsMax - $rows[2].DecapsMax - $rows[1].DecapsMax + $rows[0].DecapsMax
} |
    ConvertTo-Json -Depth 4
