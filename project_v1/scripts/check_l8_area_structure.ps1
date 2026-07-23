$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$core = Join-Path $root 'src\rtl\core\hqc_sparse_mul_b128_l8.sv'
$text = Get-Content -LiteralPath $core -Raw

if ($text -match '\(low_word\s*>>\s*shift\)' -or
    $text -match 'high_word\s*<<') {
    throw 'dual dynamic funnel shifts remain in the L8 multiplier'
}

if ($text -match '\breq_low_logical_q\b' -and
    $text -match '\btoken_low_logical_q\b') {
    throw 'duplicate request/token 128-bit payloads remain'
}

Write-Host 'PASS L8 area structure: one funnel and one bank payload'
