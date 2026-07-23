$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$memRtl = Join-Path $root 'src\rtl\mem\hqc_kem_mem128.sv'
$mulRtl = Join-Path $root 'src\rtl\core\hqc_sparse_mul_b128_l8.sv'
$setupTcl = Join-Path $root 'scripts\setup_project.tcl'
$provenance = Join-Path $root 'scripts\check_vivado_source_provenance.ps1'

$forbidden = Select-String -Path $memRtl,$setupTcl,$provenance `
    -Pattern 'hqc_mul_operand_banked8|g_mul_image|EXT_WORDS'
if ($forbidden) {
    $locations = $forbidden | ForEach-Object {
        '{0}:{1}' -f $_.Path,$_.LineNumber
    }
    throw "Materialized or replicated multiplier operand storage remains: $($locations -join ', ')"
}

$extendedAddress = Select-String -Path $mulRtl `
    -Pattern 'selected_ext_addr|req_ext_addr|src_row.*\[8:3\]'
if ($extendedAddress) {
    $locations = $extendedAddress | ForEach-Object {
        '{0}:{1}' -f $_.Path,$_.LineNumber
    }
    throw "Multiplier still addresses a materialized extended stream: $($locations -join ', ')"
}

Write-Host 'PASS L8 shared storage structure: canonical words only'
