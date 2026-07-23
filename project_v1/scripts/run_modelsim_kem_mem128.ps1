$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\kem_mem128_work'
$report = Join-Path $root 'reports\modelsim'
New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:\modelsim\win64\vlib.exe' work }
    & 'E:\modelsim\win64\vmap.exe' work work
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work `
        (Join-Path $root 'src\rtl\common\hqc_kem_pkg.sv') `
        (Join-Path $root 'src\rtl\mem\hqc_vec128_bram.sv') `
        (Join-Path $root 'src\rtl\mem\hqc_stream64_pack128.sv') `
        (Join-Path $root 'src\rtl\mem\hqc_stream128_unpack64.sv') `
        (Join-Path $root 'src\rtl\mem\hqc_mul_operand_banked8.sv') `
        (Join-Path $root 'src\rtl\mem\hqc_kem_mem128.sv') `
        (Join-Path $root 'sim\tb_kem_mem128.sv')
    if ($LASTEXITCODE -ne 0) { throw 'KEM mem128 testbench compile failed' }
    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet -L work work.tb_kem_mem128 `
        -do 'run -all; quit -f' -l (Join-Path $report 'kem_mem128_simulation.log')
    if ($LASTEXITCODE -ne 0) { throw 'KEM mem128 simulation failed' }
    $text = Get-Content (Join-Path $report 'kem_mem128_simulation.log') -Raw
    if (-not $text.Contains('KEM MEM128 TEST: PASSED')) {
        throw 'KEM mem128 pass signature was not emitted'
    }
    if ($text -notmatch '(?m)^# Errors: 0,') {
        throw 'KEM mem128 simulation reported errors'
    }
}
finally { Pop-Location }
