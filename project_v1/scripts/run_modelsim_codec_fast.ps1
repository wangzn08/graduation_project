param([switch]$RsConst, [switch]$RmUnfold, [switch]$RmStreamPeak,
      [ValidateSet(16,32)][int]$RmPeakLanes = 16, [switch]$RsPairDen, [switch]$RsCompact,
      [switch]$VendorRam, [switch]$RsActiveSpan, [switch]$FusedDecode, [switch]$InputStalls)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\codec_fast_work'
$report = Join-Path $root 'reports\modelsim'
if ($RsConst) { $sim = Join-Path $root 'sim/codec_fast_rsconst_work' }

New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

$sources = @(
    (Join-Path $root 'src\rtl\core\gf256_mul.sv'),
    (Join-Path $root 'src\rtl\core\gf256_inv.sv'),
    (Join-Path $root 'src\rtl\codec\hqc_rs_fast.sv'),
    (Join-Path $root 'src\rtl\mem\hqc_rs_coeff_rf.sv'),
    (Join-Path $root 'src\rtl\codec\hqc_rs_bram.sv'),
    (Join-Path $root 'src\rtl\codec\hqc_rm_fast.sv'),
    (Join-Path $root 'src\rtl\codec\hqc_codec_fast.sv'),
    (Join-Path $root 'sim\tb_codec_fast.sv')
)

Push-Location $sim
try {
    if (Test-Path work) { & 'E:\modelsim\win64\vdel.exe' -lib work -all }
    & 'E:\modelsim\win64\vlib.exe' work
    & 'E:\modelsim\win64\vmap.exe' work work
    $defines = @()
    if ($RsActiveSpan) { $defines += '+define+HQC_RS_ACTIVE_SPAN' }
    if ($VendorRam) {
        $defines += '+define+HQC_VIVADO'
        & 'E:/modelsim/win64/vlog.exe' -sv -work work `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv' `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv'
        if ($LASTEXITCODE) { throw 'Codec XPM compilation failed' }
    }
    if ($RsCompact -and !$RsPairDen) { throw 'RsCompact requires RsPairDen' }
    if ($RsPairDen) { $defines += '+define+HQC_RS_PAIR_DEN' }
    if ($RsCompact) { $defines += '+define+HQC_RS_PAIR_COMPACT' }
    if ($RsConst) { $defines += '+define+HQC_RS_CONST' }
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @defines @sources
    if ($LASTEXITCODE -ne 0) { throw 'Fast codec testbench compile failed' }

    $simLog = Join-Path $report "codec_explore_l${RmPeakLanes}_u$([int][bool]$RmUnfold)_s$([int][bool]$RmStreamPeak)_c$([int][bool]$RsConst)_p$([int][bool]$RsPairDen)_k$([int][bool]$RsCompact)_x$([int][bool]$VendorRam).log"
    if ($RsActiveSpan) { $simLog = $simLog.Replace('.log','_span.log') }
    if ($FusedDecode) { $simLog = $simLog.Replace('.log','_fused.log') }
    if ($InputStalls) { $simLog = $simLog.Replace('.log','_stalls.log') }
    & 'E:\modelsim\win64\vsim.exe' -c -quiet -L work work.tb_codec_fast `
        "-gRM_PEAK_LANES=$RmPeakLanes" "-gRM_FOLD_FHT=$([int](!$RmUnfold))" `
        "-gRM_STREAM_PEAK=$([int][bool]$RmStreamPeak)" `
        "-gFUSED_DECODE=$([int][bool]$FusedDecode)" "-gINPUT_STALLS=$([int][bool]$InputStalls)" `
        -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'Fast codec simulation failed' }
    $simText = Get-Content -Raw $simLog
    if ($simText -notmatch 'CODEC FAST: 200/200 PASSED' -or
        $simText -notmatch '# Errors: 0,') {
        throw 'Fast codec simulation did not complete cleanly'
    }
}
finally { Pop-Location }
