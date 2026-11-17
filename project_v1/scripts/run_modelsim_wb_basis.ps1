param([switch]$ExternalArithmetic,[switch]$RankBudget)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/wb_basis_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work,$reports | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    $defines=@()
    if($RankBudget) {$defines=@('+define+HQC_RANK_BUDGET')}
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work @defines `
        "$root/src/rtl/core/gf256_mul.sv" "$root/src/rtl/core/gf256_inv.sv" `
        "$root/src/rtl/codec/hqc_wb_basis_retire.sv" "$root/src/rtl/codec/hqc_wb_basis_ranked.sv" "$root/sim/tb_wb_basis_retire.sv"
    if($LASTEXITCODE) { throw 'WB basis compilation failed' }
    $log=Join-Path $reports 'wb_basis_retire.log'
    if($ExternalArithmetic) { $log=$log.Replace('.log','_external.log') }
    if($RankBudget) {$log=$log.Replace('.log','_ranked.log')}
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_wb_basis_retire `
        "-gEXTERNAL_ARITH=$([int][bool]$ExternalArithmetic)" -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) { throw 'WB basis simulation failed' }
    $text=Get-Content -Raw $log
    if($text -notmatch 'WB BASIS RETIRE: 128 frames / 3840 point updates PASSED' -or
       $text -notmatch '# Errors: 0,') { throw 'WB basis regression incomplete' }
} finally { Pop-Location }
