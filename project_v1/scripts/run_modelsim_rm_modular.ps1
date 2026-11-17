param([switch]$PairCarry)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/rm_modular_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work,$reports | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    $defines=@()
    if($PairCarry) {$defines=@('+define+HQC_RM_PAIRCARRY')}
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work @defines "$root/src/rtl/codec/hqc_rm_modular.sv" "$root/src/rtl/codec/hqc_rm_paircarry.sv" "$root/src/rtl/codec/hqc_addsub9.sv" "$root/sim/tb_rm_modular.sv"
    if($LASTEXITCODE) {throw 'Modular RM compilation failed'}
    $log=Join-Path $reports 'rm_modular.log'
    if($PairCarry) {$log=$log.Replace('.log','_paircarry.log')}
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_rm_modular -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'Modular RM simulation failed'}
    $result=Get-Content -Raw $log
    if($result -notmatch 'RM MODULAR: 100788 cases PASSED; reset positions=12' -or
       $result -notmatch '# Errors: 0,') {throw 'Modular RM regression incomplete'}
} finally {Pop-Location}
