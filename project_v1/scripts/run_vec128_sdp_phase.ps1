param([switch]$Route)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$out = Join-Path $root 'reports/sdp_phase_aux'
$lib = Join-Path $out 'work'
$model = 'E:/modelsim/win64'
$vivado = 'E:/vivado/Vivado/2022.2'
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
$env:PROCESSOR_ARCHITECTURE = 'AMD64'
New-Item -ItemType Directory -Force $out | Out-Null
Push-Location $out
try {
    if (-not (Test-Path $lib)) { & "$model/vlib.exe" $lib }
    & "$model/vmap.exe" work $lib
    if ($LASTEXITCODE -ne 0) { throw 'ModelSim library setup failed' }
    & "$model/vlog.exe" -sv -work work +define+HQC_VIVADO `
        "$vivado/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv" `
        "$vivado/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv" `
        "$root/src/rtl/mem/hqc_bram_sdpram.sv" `
        "$root/src/rtl/mem/hqc_vec128_sdp_phase.sv" `
        "$root/sim/tb_vec128_sdp_phase.sv"
    if ($LASTEXITCODE -ne 0) { throw 'SDP prototype compile failed' }
    $log = Join-Path $out 'simulation.log'
    & "$model/vsim.exe" -c work.tb_vec128_sdp_phase -do 'run -all; quit -f' -l $log
    $simText = Get-Content -Raw $log
    if ($LASTEXITCODE -ne 0 -or $simText -notmatch 'SDP PHASE PASS' -or
        $simText -notmatch '(?m)^# Errors: 0,') {
        throw 'SDP phase scoreboard failed'
    }
    if ($Route) {
        & "$vivado/bin/vivado.bat" -mode batch -source "$PSScriptRoot/synth_vec128_sdp_phase.tcl" `
            -log "$out/implementation.log" -journal "$out/implementation.jou"
        if ($LASTEXITCODE -ne 0) { throw 'SDP phase implementation gate failed' }
    }
} finally { Pop-Location }
