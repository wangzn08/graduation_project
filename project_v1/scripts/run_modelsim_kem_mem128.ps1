param([switch]$VendorRam)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\kem_mem128_work'
if ($VendorRam) { $sim = Join-Path $root 'sim\kem_mem128_vendor_work' }
$logName = if ($VendorRam) { 'kem_mem128_vendor_simulation.log' } else { 'kem_mem128_simulation.log' }
$report = Join-Path $root 'reports\modelsim'
New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:\modelsim\win64\vlib.exe' work }
    & 'E:\modelsim\win64\vmap.exe' work work
    $defines = @()
    if ($VendorRam) {
        $defines += '+define+HQC_VIVADO'
        & 'E:\modelsim\win64\vlog.exe' -sv -work work `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv' `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv'
        if ($LASTEXITCODE -ne 0) { throw 'XPM model compile failed' }
    }
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @defines `
        (Join-Path $root 'src\rtl\common\hqc_kem_pkg.sv') `
        (Join-Path $root 'src\rtl\mem\hqc_vec128_interleaved8.sv') `
        (Join-Path $root 'src\rtl\mem\hqc_stream64_pack128.sv') `
        (Join-Path $root 'src\rtl\mem\hqc_stream128_unpack64.sv') `
        (Join-Path $root 'src\rtl\mem\hqc_kem_mem128.sv') `
        (Join-Path $root 'sim\tb_kem_mem128.sv')
    if ($LASTEXITCODE -ne 0) { throw 'KEM mem128 testbench compile failed' }
    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet -L work work.tb_kem_mem128 `
        -do 'run -all; quit -f' -l (Join-Path $report $logName)
    if ($LASTEXITCODE -ne 0) { throw 'KEM mem128 simulation failed' }
    $text = Get-Content (Join-Path $report $logName) -Raw
    if (-not $text.Contains('KEM MEM128 TEST: PASSED')) {
        throw 'KEM mem128 pass signature was not emitted'
    }
    if ($text -notmatch '(?m)^# Errors: 0,') {
        throw 'KEM mem128 simulation reported errors'
    }
}
finally { Pop-Location }
