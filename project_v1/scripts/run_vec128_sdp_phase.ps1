param([switch]$Route, [switch]$Bridge, [switch]$GeneratedClock, [switch]$SplitBram)
$ErrorActionPreference = 'Stop'
if ($GeneratedClock -and !$Bridge) { throw 'GeneratedClock requires Bridge' }
if ($SplitBram -and $Bridge -and $Route) { throw 'Split BRAM standalone routing uses the phase harness' }
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$out = Join-Path $root $(if ($Bridge) { 'reports/sdp_bridge' } else { 'reports/sdp_phase_aux' })
if ($GeneratedClock) { $out += '_clocked' }
if ($SplitBram) { $out += '_split_bram' }
$top = if ($Bridge) { 'tb_vec128_sdp_bridge' } else { 'tb_vec128_sdp_phase' }
$pass = if ($Bridge) { 'SDP BRIDGE PASS' } else { 'SDP PHASE PASS' }
$extra = @(if ($Bridge) { "$root/src/rtl/mem/hqc_vec128_sdp_bridge.sv" })
if ($SplitBram) { $extra += '+define+HQC_VECTOR_SPLIT_BRAM' }
$lib = Join-Path $out 'work'
$model = 'E:/modelsim/win64'
$vivado = 'E:/vivado/Vivado/2022.2'
$simTop = @("work.$top")
if ($GeneratedClock) {
    $uni = "$vivado/data/verilog/src/unisims"
    $extra += @('+define+HQC_SDP_MMCM_TEST', "$uni/BUFG.v", "$uni/MMCME2_BASE.v",
        "$uni/MMCME2_ADV.v", "$vivado/data/verilog/src/glbl.v", "$root/src/rtl/mem/hqc_sdp_clock.sv")
    $simTop += 'work.glbl'
}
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
        @extra "$root/sim/$top.sv"
    if ($LASTEXITCODE -ne 0) { throw 'SDP prototype compile failed' }
    $log = Join-Path $out 'simulation.log'
    & "$model/vsim.exe" -c @simTop -do 'run -all; quit -f' -l $log
    $simText = Get-Content -Raw $log
    if ($LASTEXITCODE -ne 0 -or $simText -notmatch $pass -or
        $simText -notmatch '(?m)^# Errors: 0,') {
        throw 'SDP phase scoreboard failed'
    }
    if ($Route) {
        $env:HQC_SDP_CLOCKED = if ($GeneratedClock) { '1' } else { '0' }
        $script = if ($Bridge) { 'route_vec128_sdp_bridge.tcl' } else { 'synth_vec128_sdp_phase.tcl' }
        $routeArgs = if ($SplitBram) { @('-tclargs','split350') } else { @() }
        & "$vivado/bin/vivado.bat" -mode batch -source "$PSScriptRoot/$script" `
            -log "$out/implementation.log" -journal "$out/implementation.jou" @routeArgs
        if ($LASTEXITCODE -ne 0) { throw 'SDP phase implementation gate failed' }
    }
} finally { Pop-Location }
