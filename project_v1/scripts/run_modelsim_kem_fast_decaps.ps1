$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\kem_fast_decaps_work'
$report = Join-Path $root 'reports\modelsim'
$vectors = Join-Path $root 'sim\multikem_vectors'
$tb = Join-Path $root 'sim\tb_hqc_kem_fast_decaps.sv'

if (Test-Path -LiteralPath $vectors) {
    $resolvedVectors = (Resolve-Path -LiteralPath $vectors).Path
    if (-not $resolvedVectors.StartsWith($root.Path, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to clean vectors outside project root: $resolvedVectors"
    }
    Remove-Item -LiteralPath $resolvedVectors -Recurse -Force
}
& (Join-Path $PSScriptRoot 'generate_multikem_vectors.ps1') -Cases 10
if ($LASTEXITCODE -ne 0) { throw 'Official C decapsulation vector generation failed' }

$expectedCases = 0..9 | ForEach-Object { 'case_{0:D2}' -f $_ }
$actualCases = @(Get-ChildItem -LiteralPath $vectors -Directory | Sort-Object Name | ForEach-Object Name)
if (($actualCases.Count -ne 10) -or
    (Compare-Object -ReferenceObject $expectedCases -DifferenceObject $actualCases)) {
    throw "Vector regeneration did not produce exactly case_00 through case_09: $($actualCases -join ', ')"
}

New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (Test-Path work) { & 'E:\modelsim\win64\vdel.exe' -lib work -all }
    & 'E:\modelsim\win64\vlib.exe' work
    & 'E:\modelsim\win64\vmap.exe' work work

    $sources = @(
        (Join-Path $root 'src\rtl\common\hqc_kem_pkg.sv'),
        (Join-Path $root 'src\rtl\hash\hqc_keccak_round.sv'),
        (Join-Path $root 'src\rtl\hash\hqc_sponge_fast.sv'),
        (Join-Path $root 'src\rtl\sampler\hqc_sampler_fast.sv'),
        (Join-Path $root 'src\rtl\mem\hqc_vec128_bram.sv'),
        (Join-Path $root 'src\rtl\mem\hqc_mul_operand_banked8.sv'),
        (Join-Path $root 'src\rtl\mem\hqc_mul_idx_store8.sv'),
        (Join-Path $root 'src\rtl\mem\hqc_kem_mem128.sv'),
        (Join-Path $root 'src\rtl\core\hqc_sparse_mul_b128_l8.sv'),
        (Join-Path $root 'src\rtl\core\gf256_mul.sv'),
        (Join-Path $root 'src\rtl\core\gf256_inv.sv'),
        (Join-Path $root 'src\rtl\codec\hqc_rs_fast.sv'),
        (Join-Path $root 'src\rtl\mem\hqc_rs_coeff_rf.sv'),
        (Join-Path $root 'src\rtl\codec\hqc_rs_bram.sv'),
        (Join-Path $root 'src\rtl\codec\hqc_rm_fast.sv'),
        (Join-Path $root 'src\rtl\codec\hqc_codec_fast.sv'),
        (Join-Path $root 'src\rtl\top\hqc_hash_msg_stream.sv'),
        (Join-Path $root 'src\rtl\top\hqc_kem_seq_fast.sv'),
        (Join-Path $root 'src\rtl\top\hqc_kem_fast_core.sv'),
        $tb
    )

    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @sources
    if ($LASTEXITCODE -ne 0) { throw 'Fast decapsulation testbench compile failed' }

    $simLog = Join-Path $report 'kem_fast_decaps_simulation.log'
    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet -L work `
        work.tb_hqc_kem_fast_decaps -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'Fast decapsulation simulation failed' }
    $simText = Get-Content -Raw $simLog
    if ($simText -notmatch 'HQC FAST DECAPS: 10/10 VALID \+ 10/10 REJECT PASSED' -or
        ([regex]::Matches($simText, 'FO MUTATION CASE \d+ .*: VERIFIED')).Count -ne 10 -or
        $simText -notmatch 'FO MUTATION COVERAGE: u_body,v_body,u_tail_valid_bit0,u_tail_unused_bit5,u_tail_unused_bit7,v_last_byte,u_before_uv_boundary,v_after_uv_boundary,salt0_after_vs_boundary,salt15_last_byte' -or
        $simText -notmatch '# Errors: 0,') {
        throw 'Fast decapsulation simulation did not complete cleanly'
    }
}
finally { Pop-Location }
