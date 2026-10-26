$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\kem_fast_keygen_work'
$report = Join-Path $root 'reports\modelsim'
$tb = Join-Path $root 'sim\tb_hqc_kem_fast_keygen.sv'

& (Join-Path $PSScriptRoot 'generate_multikem_vectors.ps1') -Cases 10
if ($LASTEXITCODE -ne 0) { throw 'Official C keygen vector generation failed' }

New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:\modelsim\win64\vlib.exe' work }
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
        (Join-Path $root 'src\rtl\codec\hqc_codec_fast.sv')
    )
    foreach ($candidate in @(
        (Join-Path $root 'src\rtl\top\hqc_hash_msg_stream.sv'),
        (Join-Path $root 'src\rtl\top\hqc_kem_seq_fast.sv'),
        (Join-Path $root 'src\rtl\top\hqc_kem_fast_core.sv')
    )) {
        if (Test-Path $candidate) { $sources += $candidate }
    }
    $sources += $tb

    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @sources
    if ($LASTEXITCODE -ne 0) { throw 'Fast keygen testbench compile failed' }

    $simLog = Join-Path $report 'kem_fast_keygen_simulation.log'
    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet -L work `
        work.tb_hqc_kem_fast_keygen -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'Fast keygen simulation failed' }
    $simText = Get-Content -Raw $simLog
    if ($simText -notmatch 'HQC FAST KEYGEN: 10/10 PASSED' -or
        $simText -notmatch '# Errors: 0,') {
        throw 'Fast keygen simulation did not complete cleanly'
    }
}
finally { Pop-Location }
