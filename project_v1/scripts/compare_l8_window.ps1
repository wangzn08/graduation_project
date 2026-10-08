param([ValidateSet('window','window_range','window_range_fo')][string]$Variant = 'window')
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$reports = Join-Path $root 'reports/l8_window'
function Read-AreaRow([string]$Path, [string]$Instance) {
    foreach ($line in Get-Content -LiteralPath $Path) {
        if (-not $line.StartsWith('|')) { continue }
        $cells = @($line.Split('|') | ForEach-Object { $_.Trim() })
        if ($cells.Count -lt 12 -or $cells[1] -ne $Instance) { continue }
        $lut = [int]$cells[3]
        $ff = [int]$cells[7]
        $tiles = [int]$cells[8] + 0.5 * [int]$cells[9]
        # Paper-style resource proxy, not a measured ASIC area or routed EADP.
        $equivalentSlice = [math]::Max(
            [math]::Ceiling(($lut + 848 * $tiles) / 4),
            [math]::Ceiling(($ff + 548 * $tiles) / 8))
        return [ordered]@{
            LUT=$lut; LogicLUT=[int]$cells[4]; LUTRAM=[int]$cells[5]
            FF=$ff; BRAM36=[int]$cells[8]; BRAM18=[int]$cells[9]
            BRAMTiles=$tiles; DSP=[int]$cells[10]; EquivalentSliceProxy=$equivalentSlice
        }
    }
    throw "Missing hierarchy row $Instance in $Path"
}
function Read-Cycles([string]$Dir, [int]$Cases) {
    $maxima = [ordered]@{ keygen=0; encaps=0; decaps=0; reject=0 }
    for ($case = 0; $case -lt $Cases; $case++) {
        $path = Join-Path $Dir ('multikem_case_{0:D2}.log' -f $case)
        $text = Get-Content -LiteralPath $path -Raw
        $normalMatches = [regex]::Matches($text,
            'SIM RESULT: ALL TESTS PASSED\s+\((keygen|encaps|decaps) cycles=(\d+)\)')
        $reject = [regex]::Matches($text, 'SIM RESULT: FO REJECT PASSED\s+\(decaps cycles=(\d+)\)')
        if ($normalMatches.Count -ne 3 -or $reject.Count -ne 1 -or
            $text -notmatch '# Errors: 0,') { throw "Incomplete KEM regression: $path" }
        foreach ($match in $normalMatches) {
            $key = $match.Groups[1].Value
            $maxima[$key] = [math]::Max($maxima[$key], [int]$match.Groups[2].Value)
        }
        $maxima.reject = [math]::Max($maxima.reject, [int]$reject[0].Groups[1].Value)
    }
    return $maxima
}
$baselinePath = Join-Path $reports 'kem_baseline/hierarchy.rpt'
$windowPath = Join-Path $reports "kem_$Variant/hierarchy.rpt"
$baseline = Read-AreaRow $baselinePath 'hqc_kem_top'
$window = Read-AreaRow $windowPath 'hqc_kem_top'
$baselineMul = Read-AreaRow $baselinePath 'u_mul'
$windowMul = Read-AreaRow $windowPath 'u_mul'
$simRelative = switch ($Variant) {
    'window' { 'reports/modelsim/l8_window' }
    'window_range' { 'reports/modelsim/l8_window_range' }
    'window_range_fo' { 'reports/modelsim/l8_window_range/fo_pipeline' }
}
$simReports = Join-Path $root $simRelative
$windowSummary = Get-Content -LiteralPath (Join-Path $simReports 'multikem_summary.txt')
if ($windowSummary -notcontains 'STATUS=PASS') { throw 'Window regression has no final PASS' }
$caseLine = @($windowSummary | Where-Object { $_ -match '^CASES=' })
$windowCases = [int]($caseLine[0].Split('=')[1])
$moduleRows = [ordered]@{
    multiplier='u_mul'; codec='u_codec'; sponge='u_sponge'
    sampler='u_sampler'; memory='u_mem'; sequencer='(u_seq)'
}
$moduleComparison = [ordered]@{}
foreach ($name in $moduleRows.Keys) {
    $before = Read-AreaRow $baselinePath $moduleRows[$name]
    $after = Read-AreaRow $windowPath $moduleRows[$name]
    $moduleComparison[$name] = [ordered]@{
        Baseline=$before; Candidate=$after
        LUTDelta=($after.LUT - $before.LUT)
        FFDelta=($after.FF - $before.FF)
        BRAMTileDelta=($after.BRAMTiles - $before.BRAMTiles)
    }
}
$result = [ordered]@{
    Scope='Matched post-synthesis OOC flow; no place-and-route or board timing claim'
    Variant=$Variant
    Baseline=$baseline; Window=$window
    BaselineMultiplier=$baselineMul; WindowMultiplier=$windowMul
    ModuleComparison=$moduleComparison
    BaselineCycles10=Read-Cycles (Join-Path $root 'reports/modelsim') 10
    WindowCyclesPaired10=Read-Cycles $simReports 10
    WindowCases=$windowCases
    WindowCyclesAll=Read-Cycles $simReports $windowCases
    LUTStrictlyDecreased=($window.LUT -lt $baseline.LUT)
    BRAMTilesSaved=($baseline.BRAMTiles - $window.BRAMTiles)
    DSPZero=($window.DSP -eq 0)
    DefaultProductionWindowEnabled=$false
}
$json = $result | ConvertTo-Json -Depth 6
$comparisonName = if ($Variant -eq 'window') { 'comparison.json' } else { "comparison_$Variant.json" }
$json | Set-Content -LiteralPath (Join-Path $reports $comparisonName) -Encoding ascii
Write-Output $json
