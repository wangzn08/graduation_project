$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$work = Join-Path $root 'sim/quotient_schedule_factored_work'
$report = Join-Path $root 'reports/modelsim/quotient_schedule_factored.log'
New-Item -ItemType Directory -Force $work,(Split-Path $report -Parent) | Out-Null
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
Push-Location $work
try {
    if (!(Test-Path work)) { & E:/modelsim/win64/vlib.exe work }
    & E:/modelsim/win64/vmap.exe work work
    if ($LASTEXITCODE) { throw 'Library setup failed' }
    & E:/modelsim/win64/vlog.exe -sv -work work `
        "$root/src/rtl/codec/hqc_recovery_schedule_hybrid_compact.sv" `
        "$root/src/rtl/codec/hqc_quotient_schedule_factored.sv" `
        "$root/sim/tb_quotient_schedule_factored.sv"
    if ($LASTEXITCODE) { throw 'Schedule compilation failed' }
    & E:/modelsim/win64/vsim.exe -c -quiet -l $report work.tb_quotient_schedule_factored -do 'run -all; quit -f'
    if ($LASTEXITCODE -or (Get-Content $report -Raw) -notmatch 'QUOTIENT SCHEDULE: 1024/1024 MATCH') {
        throw 'Schedule equivalence failed'
    }
} finally {
    Pop-Location
}
