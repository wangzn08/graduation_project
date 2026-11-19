$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$work=Join-Path $root 'sim/rand_replay128_work'
$report=Join-Path $root 'reports/modelsim/rand_replay128.log'
New-Item -ItemType Directory -Force $work,(Split-Path $report -Parent) | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if (!(Test-Path work)) { & E:/modelsim/win64/vlib.exe work }
    & E:/modelsim/win64/vmap.exe work work
    if ($LASTEXITCODE) { throw 'Library setup failed' }
    & E:/modelsim/win64/vlog.exe -sv -work work "$root/src/rtl/sampler/hqc_rand_replay128.sv" "$root/sim/tb_rand_replay128.sv"
    if ($LASTEXITCODE) { throw 'Replay compilation failed' }
    & E:/modelsim/win64/vsim.exe -c -quiet -l $report work.tb_rand_replay128 -do 'run -all; quit -f'
    if ($LASTEXITCODE -or (Get-Content $report -Raw) -notmatch 'RANDOM REPLAY: 8 x 113 WORDS PASS') {
        throw 'Replay simulation failed'
    }
} finally {
    Pop-Location
}
