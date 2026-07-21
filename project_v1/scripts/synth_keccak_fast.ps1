param(
    [ValidateSet('hqc_keccak_f1600_fast', 'hqc_sponge_fast')]
    [string]$Top = 'hqc_keccak_f1600_fast'
)

$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$vivado = 'E:\vivado\Vivado\2022.2\bin\vivado.bat'
$round = Join-Path $root 'src\rtl\hash\hqc_keccak_round.sv'

$variableShift = Select-String -Path $round -Pattern '<<|>>'
if ($variableShift) { throw 'Variable shift operator found in fixed-wiring Keccak round' }

$env:PROCESSOR_ARCHITECTURE = 'AMD64'
Push-Location $root
try {
    $logStem = if ($Top -eq 'hqc_sponge_fast') {
        'task4_sponge_fast_synth'
    } else {
        'task3_keccak_fast_synth'
    }
    & $vivado -mode batch -source scripts\synth_keccak_fast.tcl `
        -log "reports\$logStem.log" `
        -journal "reports\$logStem.jou" -tclargs $Top
    if ($LASTEXITCODE -ne 0) { throw "$Top synthesis/timing failed" }
    $gate = if ($Top -eq 'hqc_sponge_fast') {
        'reports\task4_sponge_fast_gate.txt'
    } else {
        'reports\task3_keccak_fast_gate.txt'
    }
    Get-Content $gate
}
finally { Pop-Location }
