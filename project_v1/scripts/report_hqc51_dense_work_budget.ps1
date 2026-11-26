param([ValidateRange(0,7999)][int]$NonMultiplyCycles = 2000, [switch]$IncludeRoutedLeaf)
$ErrorActionPreference = 'Stop'
# Uniform word units, before addition, routing, reduction or memory overhead.
function Get-LeafProducts([int]$Words) {
    if ($Words -eq 1) { return 1 }
    $low = ($Words + 1) -shr 1
    $high = $Words -shr 1
    return (2 * (Get-LeafProducts $low) + (Get-LeafProducts $high))
}

$n = 17669
$maxWords = [int][Math]::Ceiling($n / 32)
$hybrid = [int[]]::new($maxWords+1)
$hybrid[1] = 1
for ($i=2; $i -le $maxWords; $i++) {
    $hybrid[$i] = 2*$hybrid[(($i+1) -shr 1)] + $hybrid[($i -shr 1)]
    $third = [int][Math]::Ceiling($i/3)
    $last = $i-2*$third
    if ($last -gt 0) {
        # Three real evaluations plus the three binary products of one GF(4) evaluation.
        $hybrid[$i] = [Math]::Min($hybrid[$i], 5*$hybrid[$third]+$hybrid[$last])
    }
}
$products = 4
$cycles = 8000 - $NonMultiplyCycles
$rows = foreach ($bits in 32,64,128,256) {
    $words = [int][Math]::Ceiling($n / $bits)
    $karatsuba = Get-LeafProducts $words
    [pscustomobject]@{
        LeafBits = $bits
        Words = $words
        SchoolbookLeafProductsPerRingProduct = $words * $words
        KaratsubaLeafProductsPerRingProduct = $karatsuba
        IdealKaratsubaIssueLanesAtII1 = [int][Math]::Ceiling($products * $karatsuba / $cycles)
        HybridGf4LeafProductsPerRingProduct = $hybrid[$words]
        IdealHybridGf4IssueLanesAtII1 = [int][Math]::Ceiling($products * $hybrid[$words] / $cycles)
    }
}
$physical = if ($IncludeRoutedLeaf) {
    $reportRoot = Join-Path (Split-Path $PSScriptRoot) 'reports/thesis_v51'
    foreach ($row in $rows) {
        foreach ($base in 4,8,16,32) {
            $tag = if ($row.LeafBits -ne 128) { "dense_leaf_w$($row.LeafBits)_base$base" } elseif ($base -eq 16) { 'dense_leaf_probe' } else { "dense_leaf_base$base" }
            $dir = Join-Path $reportRoot "vivado_$tag"
            if (!(Test-Path (Join-Path $dir 'timing_route.rpt'))) { continue }
            $util = Get-Content (Join-Path $dir 'utilization_route.rpt') -Raw
            $timing = Get-Content (Join-Path $dir 'timing_route.rpt') -Raw
            $status = Get-Content (Join-Path $dir 'route_status.rpt') -Raw
            $lut = [regex]::Match($util, '(?m)^\| Slice LUTs\*?\s*\|\s*(\d+)')
            $ff = [regex]::Match($util, '(?m)^\| Slice Registers\s*\|\s*(\d+)')
            $dsp = [regex]::Match($util, '(?m)^\| DSPs\s*\|\s*(\d+)')
            $clock = [regex]::Match($timing, '(?m)^\s+WNS\(ns\)[^\r\n]*\r?\n[ -]+\r?\n\s+(-?[\d.]+)\s+(-?[\d.]+)\s+(\d+)\s+\d+\s+(-?[\d.]+)\s+(-?[\d.]+)\s+(\d+)')
            if (!$lut.Success -or !$ff.Success -or !$dsp.Success -or !$clock.Success) {
                throw "Incomplete routed evidence for $tag"
            }
            $culture = [Globalization.CultureInfo]::InvariantCulture
            $wns = [double]::Parse($clock.Groups[1].Value,$culture)
            $whs = [double]::Parse($clock.Groups[4].Value,$culture)
            $lanes = $row.IdealKaratsubaIssueLanesAtII1
            [pscustomobject]@{
                LeafBits = $row.LeafBits; BaseBits = $base; IdealLanes = $lanes
                Stages = 1+[int][Math]::Log($row.LeafBits/$base,2)
                LeafLut = [int]$lut.Groups[1].Value; LeafFf = [int]$ff.Groups[1].Value
                LeafWnsNs = $wns; LeafWhsNs = $whs
                LeafTimingPass = $wns -ge 0 -and $whs -ge 0 -and $clock.Groups[3].Value -eq '0' -and
                    $clock.Groups[6].Value -eq '0' -and $dsp.Groups[1].Value -eq '0' -and
                    $status -match '(?m)# of nets with routing errors\.+\s*:\s*0\s*:'
                ReplicatedLeafLutEstimate = $lanes * [int]$lut.Groups[1].Value
                ReplicatedLeafFfEstimate = $lanes * [int]$ff.Groups[1].Value
                HybridLeafLutEstimate = $row.IdealHybridGf4IssueLanesAtII1 * [int]$lut.Groups[1].Value
            }
        }
    }
}
[pscustomobject]@{
    InputBits = $n
    RingProducts = $products
    DecapsCycleCap = 8000
    NonMultiplyCyclesReserved = $NonMultiplyCycles
    LeafIssueCycleBudget = $cycles
    Model = 'Uneven Karatsuba or hybrid with fixed GF(4) three-way splits; unit initiation interval; no memory or transform overhead'
    Candidates = @($rows)
    PhysicalLeafScreens = @($physical | Where-Object { $null -ne $_ })
} | ConvertTo-Json -Depth 3
