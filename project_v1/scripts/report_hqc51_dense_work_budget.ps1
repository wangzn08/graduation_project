param([ValidateRange(0,7999)][int]$NonMultiplyCycles = 2000)
$ErrorActionPreference = 'Stop'
# Uniform word units, before addition, routing, reduction or memory overhead.
function Get-LeafProducts([int]$Words) {
    if ($Words -eq 1) { return 1 }
    $low = ($Words + 1) -shr 1
    $high = $Words -shr 1
    return (2 * (Get-LeafProducts $low) + (Get-LeafProducts $high))
}

$n = 17669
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
    }
}
[pscustomobject]@{
    InputBits = $n
    RingProducts = $products
    DecapsCycleCap = 8000
    NonMultiplyCyclesReserved = $NonMultiplyCycles
    LeafIssueCycleBudget = $cycles
    Model = 'Uneven recursive Karatsuba, unit initiation interval, no memory or transform overhead'
    Candidates = @($rows)
} | ConvertTo-Json -Depth 3
