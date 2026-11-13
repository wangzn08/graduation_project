param([ValidateSet(8,16,32)][int]$PeakLanes = 16, [switch]$Unfold, [switch]$StreamPeak,
      [ValidateRange(0,3)][int]$TerminalBits = 0,
      [ValidateRange(1,100000)][int]$RandomCases = 512,
      [ValidateSet(8,10)][int]$TerminalWidth = 10)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\rm_fast_work'
$report = Join-Path $root 'reports\modelsim'
$dut = Join-Path $root 'src\rtl\codec\hqc_rm_fast.sv'
$tb = Join-Path $root 'sim\tb_rm_fast.sv'

New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (-not (Test-Path $dut)) { throw "Fast RM DUT is missing: $dut" }
    if (Test-Path work) { & 'E:\modelsim\win64\vdel.exe' -lib work -all }
    & 'E:\modelsim\win64\vlib.exe' work
    & 'E:\modelsim\win64\vmap.exe' work work
    $sources = @($dut,$tb)
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @sources
    if ($LASTEXITCODE -ne 0) { throw 'Fast RM testbench compile failed' }

    $simLog = Join-Path $report "rm_fast_lanes${PeakLanes}_u$([int][bool]$Unfold)_s$([int][bool]$StreamPeak)_simulation.log"
    if ($TerminalBits) { $simLog = $simLog.Replace('_simulation',"_t${TerminalBits}_simulation") }
    if ($RandomCases -ne 512) { $simLog = $simLog.Replace('_simulation',"_n${RandomCases}_simulation") }
    if ($TerminalWidth -ne 10) { $simLog = $simLog.Replace('_simulation',"_w${TerminalWidth}_simulation") }
    & 'E:\modelsim\win64\vsim.exe' -c -quiet -L work work.tb_rm_fast `
        "-gPEAK_LANES=$PeakLanes" "-gFOLD_FHT=$([int](!$Unfold))" `
        "-gSTREAM_PEAK=$([int][bool]$StreamPeak)" "-gTERMINAL_BITS=$TerminalBits" `
        "-gRANDOM_CASES=$RandomCases" "-gTERMINAL_W=$TerminalWidth" -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'Fast RM simulation failed' }
    $simText = Get-Content -Raw $simLog
    $total = 630 + $RandomCases
    if ($simText -notmatch "RM FAST: $total/$total PASSED" -or
        $simText -notmatch 'RM FAST PROTOCOL: PASSED' -or
        $simText -notmatch '# Errors: 0,') {
        throw 'Fast RM simulation did not complete cleanly'
    }
}
finally { Pop-Location }
