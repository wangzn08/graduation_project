$ErrorActionPreference = 'Stop'

$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$Gate = Join-Path $PSScriptRoot 'check_paper_beating_gate.ps1'
$TempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("hqc_paper_beating_gate_" + [guid]::NewGuid().ToString('N'))

function Write-Text([string]$Path, [string[]]$Lines) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Path) | Out-Null
    Set-Content -LiteralPath $Path -Value $Lines -Encoding ascii
}

function New-ProvenanceProject([string]$Root, [switch]$ProjectV2, [switch]$OutsideRtl) {
    Write-Text (Join-Path $Root 'scripts\setup_project.tcl') @(
        'set root [file normalize [file join $script_dir ..]]'
        'set rtl [file join $root src rtl]'
    )
    Write-Text (Join-Path $Root 'src\rtl\fixture.sv') @('module fixture; endmodule')
    Write-Text (Join-Path $Root 'sim\tb_hqc_kem_area.sv') @('module tb_hqc_kem_area; endmodule')
    $filelist = @('../src/rtl/fixture.sv', 'tb_hqc_kem_area.sv')
    if ($ProjectV2) { $filelist += '../../project_v2/src/rtl/fixture.sv' }
    if ($OutsideRtl) {
        Write-Text (Join-Path $Root '..\outside_fixture.sv') @('module outside_fixture; endmodule')
        $filelist += '../../outside_fixture.sv'
    }
    Write-Text (Join-Path $Root 'sim\modelsim_filelist_fixture.f') $filelist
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
    [string]$Tns = '0.000'
) {
    $root = Join-Path $TempRoot $Name
    Write-Text (Join-Path $root 'modelsim\simulation.log') @(
        "keygen cycles=$Keygen"
        "encaps cycles=$Encaps"
        "decaps cycles=$Decaps"
    )
    Write-Text (Join-Path $root 'post_route_utilization.rpt') @(
        '| Slice LUTs | ' + $Lut + ' |'
    )
    Write-Text (Join-Path $root 'resource_gate.txt') @(
        "DSP48_COUNT=$Dsp"
        "RAMB36_COUNT=$Ramb36"
        "RAMB18_COUNT=$Ramb18"
        ('BRAM_TILES=' + ($Ramb36 + 0.5 * $Ramb18))
    )
    Write-Text (Join-Path $root 'post_route_timing.rpt') @(
        "WNS=$Wns"
        "TNS=$Tns"
        'ACHIEVED_CLOCK_HZ=150000000'
    )
    return $root
}

function Invoke-Gate([string]$Phase, [string]$ReportRoot, [string]$SourceRoot) {
    & $Gate -Phase $Phase -ReportRoot $ReportRoot -ProjectRoot $SourceRoot
}

function Assert-GatePasses([string]$Phase, [string]$ReportRoot, [string]$SourceRoot, [string]$Label) {
    Invoke-Gate -Phase $Phase -ReportRoot $ReportRoot -SourceRoot $SourceRoot
    if ($LASTEXITCODE -ne 0) { throw "Passing fixture was rejected: $Label" }
}

function Assert-GateFails([string]$Phase, [string]$ReportRoot, [string]$SourceRoot, [string]$Label) {
    $failed = $false
    try {
        Invoke-Gate -Phase $Phase -ReportRoot $ReportRoot -SourceRoot $SourceRoot
        if ($LASTEXITCODE -ne 0) { $failed = $true }
    }
    catch {
        $failed = $true
    }
    if (-not $failed) { throw "Failing fixture accepted: $Label" }
}

try {
    if (-not (Test-Path -LiteralPath $Gate)) {
        throw "Missing gate implementation: $Gate"
    }

    $GoodProject = Join-Path $TempRoot 'project_good'
    New-ProvenanceProject -Root $GoodProject

    $pass = New-Fixture -Name 'pass'
    Assert-GatePasses -Phase A -ReportRoot $pass -SourceRoot $GoodProject -Label 'exact passing limits'
    Assert-GatePasses -Phase B -ReportRoot $pass -SourceRoot $GoodProject -Label 'exact passing limits'

    $synthOnly = New-Fixture -Name 'synth_only'
    Remove-Item -LiteralPath (Join-Path $synthOnly 'post_route_utilization.rpt'),(Join-Path $synthOnly 'post_route_timing.rpt')
    Write-Text (Join-Path $synthOnly 'post_synth_utilization.rpt') @('| Slice LUTs | 19999 |')
    Write-Text (Join-Path $synthOnly 'post_synth_timing.rpt') @(
        'WNS(ns) TNS(ns)'
        '0.000 0.000'
        '| clk | {0.000 6.667} | 6.667 |'
    )
    Assert-GatePasses -Phase A -ReportRoot $synthOnly -SourceRoot $GoodProject -Label 'SynthOnly report fallback'

    $whitespaceClock = New-Fixture -Name 'whitespace_clock'
    Remove-Item -LiteralPath (Join-Path $whitespaceClock 'post_route_utilization.rpt'),(Join-Path $whitespaceClock 'post_route_timing.rpt')
    Write-Text (Join-Path $whitespaceClock 'post_synth_utilization.rpt') @('| Slice LUTs | 19999 |')
    Write-Text (Join-Path $whitespaceClock 'post_synth_timing.rpt') @(
        'WNS(ns) TNS(ns)'
        '0.000 0.000'
        'clk    {0.000 3.333}        6.667           149.992'
    )
    Assert-GatePasses -Phase A -ReportRoot $whitespaceClock -SourceRoot $GoodProject -Label 'whitespace-delimited Vivado clock summary'

    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'dsp_one' -Dsp 1) -SourceRoot $GoodProject -Label 'one DSP'
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'keygen_equal' -Keygen 5850) -SourceRoot $GoodProject -Label 'keygen cycle equality'
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'encaps_equal' -Encaps 12300) -SourceRoot $GoodProject -Label 'encaps cycle equality'
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'decaps_equal' -Decaps 19200) -SourceRoot $GoodProject -Label 'decaps cycle equality'
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'wns_negative' -Wns '-0.001') -SourceRoot $GoodProject -Label 'negative WNS'
    Assert-GateFails -Phase B -ReportRoot (New-Fixture -Name 'wns_negative_phase_b' -Wns '-0.001') -SourceRoot $GoodProject -Label 'negative WNS in Phase B'
    Assert-GateFails -Phase A -ReportRoot (New-Fixture -Name 'tns_negative' -Tns '-0.001') -SourceRoot $GoodProject -Label 'nonzero TNS'

    $lutOver = New-Fixture -Name 'lut_phase_a' -Lut 20000
    Assert-GatePasses -Phase A -ReportRoot $lutOver -SourceRoot $GoodProject -Label '20,000 LUT Phase A reporting only'
    if ((Get-Content -Raw (Join-Path $lutOver 'paper_beating_gate.txt')) -notmatch 'SLICE_LUTS=20000') {
        throw 'Phase A did not report the 20,000-LUT overage'
    }
    Assert-GateFails -Phase B -ReportRoot $lutOver -SourceRoot $GoodProject -Label '20,000 LUT Phase B'

    $bramOver = New-Fixture -Name 'bram_phase_a' -Ramb36 28 -Ramb18 1
    Assert-GatePasses -Phase A -ReportRoot $bramOver -SourceRoot $GoodProject -Label '28.5 BRAM tiles Phase A reporting only'
    if ((Get-Content -Raw (Join-Path $bramOver 'paper_beating_gate.txt')) -notmatch 'BRAM_TILES=28.5') {
        throw 'Phase A did not report the 28.5-BRAM overage'
    }
    Assert-GateFails -Phase B -ReportRoot $bramOver -SourceRoot $GoodProject -Label '28.5 BRAM tiles Phase B'

    $badProjectV2 = Join-Path $TempRoot 'project_v2_path'
    New-ProvenanceProject -Root $badProjectV2 -ProjectV2
    Assert-GateFails -Phase A -ReportRoot $pass -SourceRoot $badProjectV2 -Label 'project_v2 provenance'

    $badOutside = Join-Path $TempRoot 'project_outside_rtl'
    New-ProvenanceProject -Root $badOutside -OutsideRtl
    Assert-GateFails -Phase A -ReportRoot $pass -SourceRoot $badOutside -Label 'outside RTL provenance'

    Write-Host 'PAPER BEATING GATE FIXTURES: PASS'
}
finally {
    Remove-Item -LiteralPath $TempRoot -Recurse -Force -ErrorAction SilentlyContinue
}
