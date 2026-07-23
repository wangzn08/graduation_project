$ErrorActionPreference = 'Stop'

$Gate = Join-Path $PSScriptRoot 'check_paper_beating_gate.ps1'
$TempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("hqc_paper_beating_gate_" + [guid]::NewGuid().ToString('N'))
$Invariant = [System.Globalization.CultureInfo]::InvariantCulture
$Failures = [System.Collections.Generic.List[string]]::new()

function Write-Text([string]$Path, [string[]]$Lines) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Path) | Out-Null
    Set-Content -LiteralPath $Path -Value $Lines -Encoding ascii
}

function Add-Failure([string]$Message) { $Failures.Add($Message) }

function New-ProvenanceProject(
    [string]$Root,
    [string]$FilelistOutside = ''
) {
    $setup = @(
        'set root [file normalize [file join $script_dir ..]]'
        'set rtl [file join $root src rtl]'
        'set packages [list [file join $root src rtl fixture.sv]]'
        'set ordered [collect_sv [file join $root src rtl]]'
        'add_files -norecurse -fileset sources_1 $ordered'
        'set xdc [file join $root constraints hqc_kem_top.xdc]'
        'add_files -norecurse -fileset constrs_1 $xdc'
    )
    Write-Text (Join-Path $Root 'scripts\setup_project.tcl') $setup
    Write-Text (Join-Path $Root 'src\rtl\fixture.sv') @('module fixture; endmodule')
    Write-Text (Join-Path $Root 'sim\tb_hqc_kem_area.sv') @('module tb_hqc_kem_area; endmodule')
    Write-Text (Join-Path $Root 'constraints\hqc_kem_top.xdc') @('create_clock -name clk -period 6.667 [get_ports clk]')
    $filelist = @('../src/rtl/fixture.sv', 'tb_hqc_kem_area.sv')
    switch ($FilelistOutside) {
        'direct' { $filelist += '../../outside_filelist.sv' }
        'include' { $filelist += '-f ../../outside_filelist.f' }
        'verilog' { $filelist += '-v ../../outside_filelist.sv' }
        'unknown' { $filelist += '-y ../../outside_filelist' }
        'project_v2' { $filelist += '../../project_v2/src/rtl/fixture.sv' }
    }
    Write-Text (Join-Path $Root 'sim\modelsim_filelist_fixture.f') $filelist
    if ($FilelistOutside -eq 'include') { Write-Text (Join-Path $Root '..\outside_filelist.f') @('../outside_filelist.sv') }
    if ($FilelistOutside -in @('direct', 'verilog', 'include')) {
        Write-Text (Join-Path $Root '..\outside_filelist.sv') @('module outside_filelist; endmodule')
    }
}

function Write-ProvenanceManifest(
    [string]$ReportRoot,
    [string]$SourceRoot,
    [string]$RootOverride = '',
    [string]$HashOverride = '',
    [string[]]$Sources = @(),
    [string[]]$Constraints = @()
) {
    $setup = Join-Path $SourceRoot 'scripts\setup_project.tcl'
    if (-not $RootOverride) { $RootOverride = [System.IO.Path]::GetFullPath($SourceRoot) }
    if (-not $HashOverride) { $HashOverride = (Get-FileHash -LiteralPath $setup -Algorithm SHA256).Hash }
    if (-not $Sources) { $Sources = @((Join-Path $SourceRoot 'src\rtl\fixture.sv')) }
    if (-not $Constraints) { $Constraints = @((Join-Path $SourceRoot 'constraints\hqc_kem_top.xdc')) }
    $lines = @(
        "SETUP_SHA256=$HashOverride"
        "PROJECT_ROOT=$RootOverride"
        'TOP=hqc_kem_top'
    )
    $lines += $Sources | ForEach-Object { "SOURCE=$([System.IO.Path]::GetFullPath($_))" }
    $lines += $Constraints | ForEach-Object { "CONSTRAINT=$([System.IO.Path]::GetFullPath($_))" }
    Write-Text (Join-Path $ReportRoot 'source_provenance_manifest.txt') $lines
}

function Write-Identity([string]$Root, [string]$Top, [string]$Stage, [string]$RunId) {
    Write-Text (Join-Path $Root 'paper_beating_report_identity.txt') @(
        "REPORT_ID=$RunId"
        "TOP=$Top"
        "COMPLETED_STAGE=$Stage"
    )
}

function Write-StageReports(
    [string]$Root,
    [string]$Stage,
    [string]$Top,
    [string]$RunId,
    [int]$Lut,
    [string]$Wns,
    [string]$Tns,
    [double]$AchievedHz
) {
    $prefix = switch ($Stage) {
        'route' { 'post_route' }
        'route_physopt' { 'post_route_physopt' }
        default { 'post_synth' }
    }
    Write-Text (Join-Path $Root "$prefix`_utilization.rpt") @(
        "| Slice LUTs | $Lut |"
        "HQC_REPORT_ID=$RunId"
        "HQC_TOP=$Top"
        "HQC_STAGE=$Stage"
    )
    Write-Text (Join-Path $Root "$prefix`_timing.rpt") @(
        "WNS=$Wns"
        "TNS=$Tns"
        ("ACHIEVED_CLOCK_HZ=" + $AchievedHz.ToString('R', $Invariant))
        "HQC_REPORT_ID=$RunId"
        "HQC_TOP=$Top"
        "HQC_STAGE=$Stage"
    )
}

function New-Fixture(
    [string]$Name,
    [int]$Keygen = 5849,
    [int]$Encaps = 12299,
    [int]$Decaps = 19199,
    [int]$Lut = 19999,
    [int]$Ramb36 = 28,
    [int]$Ramb18 = 0,
    [int]$Dsp = 0,
    [string]$Wns = '0.000',
    [string]$Tns = '0.000',
    [double]$AchievedHz = 150000000,
    [string]$Top = 'hqc_kem_top',
    [string]$Stage = 'route',
    [string]$RunId = 'fixture',
    [switch]$RawCycleMetrics,
    [switch]$OldDspFirst,
    [switch]$DuplicateDsp
) {
    $root = Join-Path $TempRoot $Name
    $sim = if ($RawCycleMetrics) {
        @(
            'SIM RESULT: FAILED (keygen cycles=1)'
            "keygen cycles=$Keygen"
            "encaps cycles=$Encaps"
            "decaps cycles=$Decaps"
        )
    } else {
        @(
            "SIM RESULT: ALL TESTS PASSED  (keygen cycles=$Keygen)"
            "SIM RESULT: ALL TESTS PASSED  (encaps cycles=$Encaps)"
            "SIM RESULT: ALL TESTS PASSED  (decaps cycles=$Decaps)"
        )
    }
    Write-Text (Join-Path $root 'modelsim\simulation.log') $sim
    Write-Identity -Root $root -Top $Top -Stage $Stage -RunId $RunId
    Write-StageReports -Root $root -Stage $Stage -Top $Top -RunId $RunId -Lut $Lut -Wns $Wns -Tns $Tns -AchievedHz $AchievedHz
    $resource = @()
    if ($OldDspFirst) { $resource += 'OLD_DSP48_COUNT=1' }
    $resource += "DSP48_COUNT=$Dsp"
    if ($DuplicateDsp) { $resource += "DSP48_COUNT=$Dsp" }
    $resource += @(
        "RAMB36_COUNT=$Ramb36"
        "RAMB18_COUNT=$Ramb18"
        ('BRAM_TILES=' + ($Ramb36 + 0.5 * $Ramb18))
        "HQC_REPORT_ID=$RunId"
        "HQC_TOP=$Top"
        "HQC_STAGE=$Stage"
    )
    Write-Text (Join-Path $root 'resource_gate.txt') $resource
    return $root
}

function Invoke-Gate([string]$Phase, [string]$ReportRoot, [string]$SourceRoot) {
    $manifest = Join-Path $ReportRoot 'source_provenance_manifest.txt'
    if (-not (Test-Path -LiteralPath $manifest)) { Write-ProvenanceManifest -ReportRoot $ReportRoot -SourceRoot $SourceRoot }
    $global:LASTEXITCODE = 0
    $exception = $null
    try {
        & $Gate -Phase $Phase -ReportRoot $ReportRoot -ProjectRoot $SourceRoot | Out-Null
    }
    catch {
        $exception = $_.Exception.Message
    }
    [pscustomobject]@{
        ExitCode = $LASTEXITCODE
        Exception = $exception
        Report = if (Test-Path (Join-Path $ReportRoot 'paper_beating_gate.txt')) { Get-Content -Raw (Join-Path $ReportRoot 'paper_beating_gate.txt') } else { '' }
    }
}

function Assert-GatePasses([string]$Phase, [string]$ReportRoot, [string]$SourceRoot, [string]$Label) {
    $result = Invoke-Gate -Phase $Phase -ReportRoot $ReportRoot -SourceRoot $SourceRoot
    if ($result.Exception) { Add-Failure "$Label threw instead of returning success: $($result.Exception)"; return }
    if ($result.ExitCode -ne 0) { Add-Failure "Passing fixture was rejected: $Label" }
}

function Assert-GateFails([string]$Phase, [string]$ReportRoot, [string]$SourceRoot, [string]$Label, [string]$ExpectedGate, [string[]]$ExpectedPass = @()) {
    $result = Invoke-Gate -Phase $Phase -ReportRoot $ReportRoot -SourceRoot $SourceRoot
    if ($result.Exception) { Add-Failure "$Label threw instead of returning LASTEXITCODE=1: $($result.Exception)"; return }
    if ($result.ExitCode -eq 0) { Add-Failure "Failing fixture accepted: $Label" }
    if ($result.Report -notmatch "(?m)^$([regex]::Escape($ExpectedGate))=FAIL\b") {
        Add-Failure "$Label did not name $ExpectedGate as FAIL"
    }
    foreach ($gate in $ExpectedPass) {
        if ($result.Report -notmatch "(?m)^$([regex]::Escape($gate))=PASS\b") {
            Add-Failure "$Label did not preserve $gate as PASS"
        }
    }
}

function Assert-ReportContains([string]$ReportRoot, [string]$Pattern, [string]$Label) {
    $report = Get-Content -Raw (Join-Path $ReportRoot 'paper_beating_gate.txt')
    if ($report -notmatch $Pattern) { Add-Failure "$Label did not report $Pattern" }
}

try {
    if (-not (Test-Path -LiteralPath $Gate)) { throw "Missing gate implementation: $Gate" }

    $GoodProject = Join-Path $TempRoot 'project_good'
    New-ProvenanceProject -Root $GoodProject
    $pass = New-Fixture -Name 'pass'
    Assert-GatePasses -Phase A -ReportRoot $pass -SourceRoot $GoodProject -Label 'exact passing limits'
    Assert-GatePasses -Phase B -ReportRoot $pass -SourceRoot $GoodProject -Label 'exact passing limits'
    $physoptPass = New-Fixture -Name 'physopt_pass' -Stage route_physopt
    Assert-GatePasses -Phase A -ReportRoot $physoptPass -SourceRoot $GoodProject -Label 'post-route phys-opt reports'

    $nativeTiming = New-Fixture -Name 'native_timing' -Stage synth
    Write-Text (Join-Path $nativeTiming 'post_synth_timing.rpt') @(
        'WNS(ns) TNS(ns)'
        '0.000 0.000'
        'clk    {0.000 3.333}        6.667           149.992'
        'ACHIEVED_CLOCK_HZ=150000000'
        'HQC_REPORT_ID=fixture'
        'HQC_TOP=hqc_kem_top'
        'HQC_STAGE=synth'
    )
    Assert-GatePasses -Phase A -ReportRoot $nativeTiming -SourceRoot $GoodProject -Label 'native whitespace timing summary'

    $modelsimPrefix = New-Fixture -Name 'modelsim_prefix'
    Write-Text (Join-Path $modelsimPrefix 'modelsim\simulation.log') @(
        '# SIM RESULT: ALL TESTS PASSED  (keygen cycles=5849)'
        '# SIM RESULT: ALL TESTS PASSED  (encaps cycles=12299)'
        '# SIM RESULT: ALL TESTS PASSED  (decaps cycles=19199)'
    )
    Assert-GatePasses -Phase A -ReportRoot $modelsimPrefix -SourceRoot $GoodProject -Label 'ModelSim transcript-prefixed signatures'

    $staleRoute = New-Fixture -Name 'stale_route_fresh_synth' -Top hqc_kem_top -Stage synth -RunId fresh_synth
    Write-StageReports -Root $staleRoute -Stage route -Top hqc_kem_top -RunId stale_route -Lut 19999 -Wns '0.000' -Tns '0.000' -AchievedHz 150000000
    Assert-GateFails -Phase A -ReportRoot $staleRoute -SourceRoot $GoodProject -Label 'stale route plus fresh synth' -ExpectedGate 'REPORT_COHERENCE' -ExpectedPass @('REPORT_IDENTITY')

    $stalePhysopt = New-Fixture -Name 'stale_physopt_fresh_route' -Top hqc_kem_top -Stage route -RunId fresh_route
    Write-StageReports -Root $stalePhysopt -Stage route_physopt -Top hqc_kem_top -RunId stale_physopt -Lut 19999 -Wns '0.000' -Tns '0.000' -AchievedHz 150000000
    Assert-GateFails -Phase A -ReportRoot $stalePhysopt -SourceRoot $GoodProject -Label 'stale physopt plus fresh route' -ExpectedGate 'REPORT_COHERENCE' -ExpectedPass @('REPORT_IDENTITY')

    foreach ($kind in @('direct', 'include', 'verilog', 'unknown', 'project_v2')) {
        $project = Join-Path $TempRoot "filelist_$kind"
        New-ProvenanceProject -Root $project -FilelistOutside $kind
        Assert-GateFails -Phase A -ReportRoot $pass -SourceRoot $project -Label "filelist $kind outside RTL" -ExpectedGate 'PROVENANCE'
    }

    $rootRedirect = New-Fixture -Name 'manifest_root_redirect'
    Write-ProvenanceManifest -ReportRoot $rootRedirect -SourceRoot $GoodProject -RootOverride (Join-Path $TempRoot 'redirected_project')
    Assert-GateFails -Phase A -ReportRoot $rootRedirect -SourceRoot $GoodProject -Label 'manifest root redirection' -ExpectedGate 'PROVENANCE'

    $externalXdc = New-Fixture -Name 'manifest_external_xdc'
    $outsideXdc = Join-Path $TempRoot 'outside\outside.xdc'
    Write-Text $outsideXdc @('create_clock -name bad -period 10 [get_ports clk]')
    Write-ProvenanceManifest -ReportRoot $externalXdc -SourceRoot $GoodProject -Constraints @($outsideXdc)
    Assert-GateFails -Phase A -ReportRoot $externalXdc -SourceRoot $GoodProject -Label 'manifest external XDC' -ExpectedGate 'PROVENANCE'

    $externalHeaders = New-Fixture -Name 'manifest_external_headers'
    $outsideVhd = Join-Path $TempRoot 'outside\outside.vhd'
    $outsideVh = Join-Path $TempRoot 'outside\outside.vh'
    Write-Text $outsideVhd @('entity outside_vhd is end outside_vhd;')
    Write-Text $outsideVh @('`define OUTSIDE 1')
    Write-ProvenanceManifest -ReportRoot $externalHeaders -SourceRoot $GoodProject -Sources @((Join-Path $GoodProject 'src\rtl\fixture.sv'), $outsideVhd, $outsideVh)
    Assert-GateFails -Phase A -ReportRoot $externalHeaders -SourceRoot $GoodProject -Label 'manifest external VHD and VH' -ExpectedGate 'PROVENANCE'

    $staleSetup = New-Fixture -Name 'manifest_stale_setup'
    Write-ProvenanceManifest -ReportRoot $staleSetup -SourceRoot $GoodProject
    Add-Content -LiteralPath (Join-Path $GoodProject 'scripts\setup_project.tcl') -Value '# stale manifest regression' -Encoding ascii
    Assert-GateFails -Phase A -ReportRoot $staleSetup -SourceRoot $GoodProject -Label 'manifest stale setup hash' -ExpectedGate 'PROVENANCE'
    New-ProvenanceProject -Root $GoodProject

    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'dsp_a' -Dsp 1) -SourceRoot $GoodProject -Label 'one DSP in Phase A' -ExpectedGate 'DSP48'
    Assert-GateFails -Phase B -ReportRoot (New-Fixture -Name 'dsp_b' -Dsp 1) -SourceRoot $GoodProject -Label 'one DSP in Phase B' -ExpectedGate 'DSP48'
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'wns_a' -Wns '-0.001') -SourceRoot $GoodProject -Label 'negative WNS in Phase A' -ExpectedGate 'WNS'
    Assert-GateFails -Phase B -ReportRoot (New-Fixture -Name 'wns_b' -Wns '-0.001') -SourceRoot $GoodProject -Label 'negative WNS in Phase B' -ExpectedGate 'WNS'
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'tns_a' -Tns '-0.001') -SourceRoot $GoodProject -Label 'nonzero TNS in Phase A' -ExpectedGate 'TNS'
    Assert-GateFails -Phase B -ReportRoot (New-Fixture -Name 'tns_b' -Tns '-0.001') -SourceRoot $GoodProject -Label 'nonzero TNS in Phase B' -ExpectedGate 'TNS'

    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'keygen_cycles_equal' -Keygen 5850) -SourceRoot $GoodProject -Label 'keygen cycle equality' -ExpectedGate 'KEYGEN_CYCLES'
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'encaps_cycles_equal' -Encaps 12300) -SourceRoot $GoodProject -Label 'encaps cycle equality' -ExpectedGate 'ENCAPS_CYCLES'
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'decaps_cycles_equal' -Decaps 19200) -SourceRoot $GoodProject -Label 'decaps cycle equality' -ExpectedGate 'DECAPS_CYCLES'

    $keygenHz = 1e6 * 5849 / 39.0
    $encapsHz = 1e6 * 12299 / 82.0
    $decapsHz = 1e6 * 19199 / 128.0
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'keygen_latency_equal' -Encaps 12297 -Decaps 19196 -AchievedHz $keygenHz) -SourceRoot $GoodProject -Label 'keygen latency equality' -ExpectedGate 'KEYGEN_LATENCY' -ExpectedPass @('KEYGEN_CYCLES', 'ENCAPS_LATENCY', 'DECAPS_LATENCY')
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'encaps_latency_equal' -Decaps 19198 -AchievedHz $encapsHz) -SourceRoot $GoodProject -Label 'encaps latency equality' -ExpectedGate 'ENCAPS_LATENCY' -ExpectedPass @('ENCAPS_CYCLES', 'KEYGEN_LATENCY', 'DECAPS_LATENCY')
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'decaps_latency_equal' -AchievedHz $decapsHz) -SourceRoot $GoodProject -Label 'decaps latency equality' -ExpectedGate 'DECAPS_LATENCY' -ExpectedPass @('DECAPS_CYCLES', 'KEYGEN_LATENCY', 'ENCAPS_LATENCY')

    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'failed_sim_metrics' -RawCycleMetrics) -SourceRoot $GoodProject -Label 'failed simulation metrics before raw cycles' -ExpectedGate 'REPORT_PARSE'
    Assert-GatePasses -Phase A -ReportRoot (New-Fixture -Name 'old_dsp_prefix' -OldDspFirst) -SourceRoot $GoodProject -Label 'old DSP prefix before anchored metric'
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'duplicate_dsp' -DuplicateDsp) -SourceRoot $GoodProject -Label 'duplicate DSP metrics' -ExpectedGate 'REPORT_PARSE'

    $lutOver = New-Fixture -Name 'lut_phase_a' -Lut 20000
    Assert-GatePasses -Phase A -ReportRoot $lutOver -SourceRoot $GoodProject -Label '20,000 LUT Phase A reporting only'
    Assert-ReportContains -ReportRoot $lutOver -Pattern '(?m)^SLICE_LUTS=20000\r?$' -Label '20,000 LUT Phase A'
    Assert-GateFails -Phase B -ReportRoot $lutOver -SourceRoot $GoodProject -Label '20,000 LUT Phase B' -ExpectedGate 'SLICE_LUTS'
    $bramOver = New-Fixture -Name 'bram_phase_a' -Ramb36 28 -Ramb18 1
    Assert-GatePasses -Phase A -ReportRoot $bramOver -SourceRoot $GoodProject -Label '28.5 BRAM tiles Phase A reporting only'
    Assert-ReportContains -ReportRoot $bramOver -Pattern '(?m)^BRAM_TILES=28.5\r?$' -Label '28.5 BRAM Phase A'
    Assert-GateFails -Phase B -ReportRoot $bramOver -SourceRoot $GoodProject -Label '28.5 BRAM tiles Phase B' -ExpectedGate 'BRAM_TILES'

    if ($Failures.Count) { throw ($Failures -join [Environment]::NewLine) }
    Write-Host 'PAPER BEATING GATE FIXTURES: PASS'
    $global:LASTEXITCODE = 0
}
finally {
    Remove-Item -LiteralPath $TempRoot -Recurse -Force -ErrorAction SilentlyContinue
}
