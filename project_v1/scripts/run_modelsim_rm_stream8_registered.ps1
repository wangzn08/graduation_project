$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/rm_stream8_registered_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work,$reports | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    $defines=@()

    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work @defines "$root/src/rtl/codec/hqc_rm_stream8.sv" "$root/src/rtl/codec/hqc_rm_stream8_prefill.sv" "$root/src/rtl/codec/hqc_rm_stream8_compact.sv" "$root/src/rtl/codec/hqc_rm_sdf8_bram.sv" "$root/src/rtl/codec/hqc_rm_stream8_prefetch.sv" "$root/src/rtl/codec/hqc_rm_sdf8_registered.sv" "$root/src/rtl/codec/hqc_rm_stream8_registered.sv" "$root/sim/tb_rm_stream8_registered.sv"
    if($LASTEXITCODE) {throw 'Modular RM compilation failed'}
    $log=Join-Path $reports 'rm_stream8_registered.log'

    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_rm_stream8_registered -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'Modular RM simulation failed'}
    $result=Get-Content -Raw $log
    if($result -notmatch 'RM STREAM8 REGISTERED: 100788 cases PASSED; reset positions=12' -or
       $result -notmatch 'RM STREAM8 REGISTERED BURST: 64 ordered frames including idle gaps PASSED' -or
       $result -notmatch '# Errors: 0,') {throw 'Modular RM regression incomplete'}
} finally {Pop-Location}
