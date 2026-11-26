param(
    [Parameter(Mandatory)][ValidatePattern('^[a-z0-9_]+$')][string]$Variant,
    [ValidatePattern('^[a-z0-9_]+$')][string]$RouteTag = 'target175',
    [ValidateRange(1,100)][int]$Cases = 100,
    [switch]$ReportOnly
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$reports = Join-Path $root 'reports/thesis_v51'
$synth = Join-Path $reports "vivado_$Variant"
$route = Join-Path $synth "route_$RouteTag"
$sim = Join-Path $reports $(if ($Variant -eq 'baseline') { 'modelsim_keygen' } else { "modelsim_$Variant" })
$invariant = [Globalization.CultureInfo]::InvariantCulture
$referencePath = Join-Path $reports 'kat_ref/reference_gate.txt'
$ablation = $Variant -match '^ablation_(control|mul|decode|joint|joint_public_r2)$'
if ($ablation) {
    $synthConfig = ConvertFrom-StringData (Get-Content -Raw -LiteralPath (Join-Path $synth 'configuration.txt'))
    if ($synthConfig.VARIANT -ne $Variant -or $synthConfig.PART -ne 'xc7a200tfbg484-3' -or
        $synthConfig.GENERICS -ne 'P=2 OMEGA=67 OMEGA_R=76 OMEGA_E=76 MAX_W=76') {
        throw 'Ablation synthesis configuration mismatch'
    }
}

function Read-Log([string]$Operation, [string]$Pattern) {
    $path = Join-Path $sim "${Operation}_$Cases.log"
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) {
        $path = Join-Path $sim "${Operation}_${Cases}_profile.log"
    }
    $value = Get-Content -Raw -LiteralPath $path
    if ($value -match '(?m)^#\s+\*\*\s+(Fatal|Error):' -or
        $value -notmatch '(?m)^# Errors: 0,') {
        throw "Simulation errors in $path"
    }
    $matches = [regex]::Matches($value, $Pattern)
    if ($matches.Count -ne 1) { throw "Missing unique $Cases-case PASS marker in $path" }
    if ($ablation) {
        $config = Get-Content -Raw -LiteralPath "$path.json" | ConvertFrom-Json
        if ($config.variant -ne $Variant -or $config.revision -ne $synthConfig.REVISION -or
            $config.dirty -ne 0 -or $config.cases -ne $Cases -or $config.operation -ne $Operation -or
            $config.log_sha256 -ne (Get-FileHash -LiteralPath $path).Hash -or
            $config.reference_sha256 -ne (Get-FileHash -LiteralPath $referencePath).Hash -or
            (Compare-Object -ReferenceObject @($synthConfig.DEFINES -split '\s+') -DifferenceObject @($config.defines))) {
            throw "Ablation simulation provenance mismatch in $path"
        }
    }
    $matches[0]
}

function Resource([string]$Label) {
    $pattern = '(?m)^\|\s*' + [regex]::Escape($Label) + '\*?\s*\|\s*([\d.]+)\s*\|'
    $match = [regex]::Match($util, $pattern)
    if (!$match.Success) { throw "Missing $Label in $route utilization" }
    [double]::Parse($match.Groups[1].Value, $invariant)
}

$reference = Get-Content -Raw -LiteralPath $referencePath
if ($reference -notmatch '(?m)^STATUS=PASS\r?$') { throw 'Pinned C/reference gate is missing or failed' }
$kg = Read-Log 'keygen' "(?m)^# HQC51 KEYGEN PASS: cases=$Cases cycles=(\d+)\.\.(\d+)\r?$"
$enc = Read-Log 'encaps' "(?m)^# HQC51 ENCAPS PASS: cases=$Cases cycles=(\d+)\.\.(\d+)\r?$"
$dec = Read-Log 'decaps' "(?m)^# HQC51 DECAPS PASS: cases=$Cases valid=(\d+)\.\.(\d+) reject=(\d+)\.\.(\d+) cycles\r?$"
$keygenMin = [int]$kg.Groups[1].Value
$keygen = [int]$kg.Groups[2].Value
$encapsMin = [int]$enc.Groups[1].Value
$encaps = [int]$enc.Groups[2].Value
$decapsMin = [int]$dec.Groups[1].Value
$decaps = [int]$dec.Groups[2].Value
$rejectMin = [int]$dec.Groups[3].Value
$reject = [int]$dec.Groups[4].Value
if ($keygenMin -le 0 -or $encapsMin -le 0 -or $decapsMin -le 0 -or $rejectMin -le 0 -or
    $keygenMin -gt $keygen -or $encapsMin -gt $encaps -or $decapsMin -gt $decaps -or $rejectMin -gt $reject) {
    throw 'Invalid measured cycle intervals'
}
$observedFixed = $keygenMin -eq $keygen -and $encapsMin -eq $encaps -and
    $decapsMin -eq $decaps -and $rejectMin -eq $reject -and $decaps -eq $reject

$gate = ConvertFrom-StringData (Get-Content -Raw -LiteralPath (Join-Path $route 'route_gate.txt'))
if ($gate.VARIANT -ne $Variant -or $gate.SCOPE -ne 'OOC_REFERENCE_CLOCK_NOT_BOARD_SIGNOFF') {
    throw 'Route receipt is from a different variant or scope'
}
$checkpoint = Join-Path $synth 'post_synth.dcp'
if ($gate.POSTOPT_INPUT_ROUTE) {
    if ($gate.POSTOPT_INPUT_ROUTE -notmatch '^[a-z0-9_]+$') { throw 'Invalid source route tag' }
    $checkpoint = Join-Path $synth "route_$($gate.POSTOPT_INPUT_ROUTE)/post_route.dcp"
}
if (!(Test-Path -LiteralPath (Join-Path $route 'post_route.dcp') -PathType Leaf) -or
    !(Test-Path -LiteralPath $checkpoint -PathType Leaf)) { throw 'Missing checkpoint' }
$blob = & git -C $root hash-object -- $checkpoint
if ($LASTEXITCODE -or $blob -ne $gate.ROUTE_INPUT_BLOB) { throw 'Stale route input checkpoint' }

$util = Get-Content -Raw -LiteralPath (Join-Path $route 'utilization_route.rpt')
$status = Get-Content -Raw -LiteralPath (Join-Path $route 'route_status.rpt')
$timing = Get-Content -Raw -LiteralPath (Join-Path $route 'timing_route.rpt')
$lut = Resource 'Slice LUTs'
$ff = Resource 'Slice Registers'
$bram = Resource 'Block RAM Tile'
$dsp = Resource 'DSPs'
$period = [double]::Parse($gate.PERIOD_NS, $invariant)
$wns = [double]::Parse($gate.WNS_NS, $invariant)
$whs = [double]::Parse($gate.WHS_NS, $invariant)
$summary = [regex]::Match($timing, '(?m)^\s+WNS\(ns\)[^\r\n]*\r?\n[ -]+\r?\n\s+(-?[0-9.]+)\s+(-?[0-9.]+)\s+(\d+)\s+\d+\s+(-?[0-9.]+)\s+(-?[0-9.]+)\s+(\d+)')
if (!$summary.Success) { throw 'Missing routed timing summary' }
$tns = [double]::Parse($summary.Groups[2].Value, $invariant)
$ths = [double]::Parse($summary.Groups[5].Value, $invariant)
$failedSetup = [int]$summary.Groups[3].Value
$failedHold = [int]$summary.Groups[6].Value
$timed = $gate.TIMING_GATE -eq 'PASS' -and $wns -ge 0 -and $whs -ge 0 -and
    $tns -eq 0 -and $ths -eq 0 -and $failedSetup -eq 0 -and $failedHold -eq 0 -and
    $gate.INTERNAL_TIMING_COVERAGE -eq 'PASS' -and $gate.DRC_ERROR_CRITICAL_WARNING -eq '0' -and
    $gate.LATCH_COUNT -eq '0' -and $gate.DSP_COUNT -eq '0' -and $dsp -eq 0 -and
    $status -match '(?m)# of nets with routing errors\.+\s*:\s*0\s*:'
$targetClock = $period -gt 0 -and $period -le (1000.0 / 175.0 + 1e-8)
$areaProxy = [Math]::Max(($lut + 848*$bram)/4, ($ff + 548*$bram)/8)
$at = $null
if ($timed -and $Cases -eq 100 -and $observedFixed) {
    $at = $areaProxy * ($keygen + $encaps + $decaps) * $period / 1e6
}
$areas = $lut -le 20000 -and $ff -le 13000 -and $bram -le 20 -and $dsp -eq 0
$caps = $keygen -le 3000 -and $encaps -le 5100 -and $decaps -le 8000 -and $reject -le 8000
$cycles = $caps -and $observedFixed
$screenPass = $Cases -eq 100 -and $areas -and $cycles -and $targetClock -and $timed -and $null -ne $at -and $at -le 700
# No design-level noninterference/deadline proof is verified by this KAT reporter.
$pass = $false
[pscustomobject][ordered]@{
    Variant = $Variant; RouteTag = $RouteTag; CorpusCountPerOperation = $Cases
    Lut = $lut; Ff = $ff; Bram36 = $bram; Dsp = $dsp
    KeyGenMin = $keygenMin; EncapsMin = $encapsMin; DecapsMin = $decapsMin; FoRejectMin = $rejectMin
    KeyGenMax = $keygen; EncapsMax = $encaps; DecapsMax = $decaps; FoRejectMax = $reject
    PeriodNs = $period; WnsNs = $wns; WhsNs = $whs; TnsNs = $tns; ThsNs = $ths
    FailingSetupEndpoints = $failedSetup; FailingHoldEndpoints = $failedHold
    ESliceProxy = $areaProxy; AT_ESlice_ms = $at
    AreaPass = $areas; CycleCapsPass = $caps; CyclePass = $cycles
    ObservedFixedCyclesPass = $observedFixed; FixedCycleProof = 'NOT_VERIFIED'
    TargetClock = $targetClock; RoutedTimingPass = $timed; EmpiricalPointPass = $screenPass
    WholeKemPointPass = $pass
} | ConvertTo-Json
if (!$pass -and !$ReportOnly) { exit 1 }
