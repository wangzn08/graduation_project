$ErrorActionPreference='Stop'
$root=Resolve-Path (Join-Path $PSScriptRoot '..')
$sim=Join-Path $root 'sim\kem_mem_owner_work'
$report=Join-Path $root 'reports\modelsim'
New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE='E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE='E:\modelsim\LICENSE.TXT'
Push-Location $sim
try {
    if(-not(Test-Path work)){ & 'E:\modelsim\win64\vlib.exe' work }
    & 'E:\modelsim\win64\vmap.exe' work work
    & 'E:\modelsim\win64\vlog.exe' -sv -work work `
        (Join-Path $root 'src\rtl\mem\hqc_bram_sdpram.sv') `
        (Join-Path $root 'src\rtl\mem\hqc_kem_mem.sv') `
        (Join-Path $root 'sim\tb_kem_mem_owner.sv')
    if($LASTEXITCODE-ne 0){throw 'KEM memory owner compile failed'}
    & 'E:\modelsim\win64\vsim.exe' -c -quiet -L work work.tb_kem_mem_owner `
        -do 'run -all; quit -f' -l (Join-Path $report 'kem_mem_owner_simulation.log')
    if($LASTEXITCODE-ne 0){throw 'KEM memory owner simulation failed'}
} finally { Pop-Location }
