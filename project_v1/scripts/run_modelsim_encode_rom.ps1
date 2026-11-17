$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
& (Join-Path $PSScriptRoot 'generate_module_vectors.ps1') -Mode codec -Cases 100
$work=Join-Path $root 'sim/encode_rom_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work,$reports | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work "$root/src/rtl/codec/hqc_codec_encode_rom.sv" "$root/sim/tb_codec_encode_rom.sv"
    if($LASTEXITCODE) {throw 'ROM encoder compile failed'}
    $log=Join-Path $reports 'encode_rom.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_codec_encode_rom -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'ROM encoder simulation failed'}
    $result=Get-Content -Raw $log
    if($result -notmatch 'ROM ENCODER: 100 C frames PASSED' -or $result -notmatch '# Errors: 0,') {throw 'ROM encoder regression incomplete'}
} finally {Pop-Location}
