param(
    [ValidateSet('A', 'B')][string]$Phase = 'A',
    [string]$ReportRoot = (Join-Path $PSScriptRoot '..\reports'),
    [string]$ProjectRoot = (Join-Path $PSScriptRoot '..')
)

$ErrorActionPreference = 'Stop'
$Invariant = [System.Globalization.CultureInfo]::InvariantCulture
$ReportRoot = [System.IO.Path]::GetFullPath($ReportRoot)
$ProjectRoot = [System.IO.Path]::GetFullPath($ProjectRoot)
$Output = Join-Path $ReportRoot 'paper_beating_gate.txt'
$results = [System.Collections.Generic.List[string]]::new()
$metrics = [System.Collections.Generic.List[string]]::new()
$errors = [System.Collections.Generic.List[string]]::new()
$gateEvaluated = $false

function Add-Gate([string]$Name, [bool]$Passed, [string]$Detail) {
    $status = if ($Passed) { 'PASS' } else { 'FAIL' }
    $results.Add("$Name=$status $Detail")
    if (-not $Passed) { $errors.Add("${Name}: $Detail") }
}

function Read-RequiredText([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { throw "Missing report: $Path" }
    return Get-Content -LiteralPath $Path -Raw
}

function Read-RequiredInt([string]$Text, [string[]]$Patterns, [string]$Name) {
    foreach ($pattern in $Patterns) {
        $match = [regex]::Match($Text, $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::Multiline)
        if ($match.Success) { return [int]($match.Groups[1].Value -replace ',', '') }
    }
    throw "Unable to parse $Name"
}

function Read-RequiredDouble([string]$Text, [string[]]$Patterns, [string]$Name) {
    foreach ($pattern in $Patterns) {
        $match = [regex]::Match($Text, $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::Multiline)
        if ($match.Success) { return [double]::Parse($match.Groups[1].Value, $Invariant) }
    }
    throw "Unable to parse $Name"
}

function Test-SourceProvenance([string]$Root) {
    $violations = [System.Collections.Generic.List[string]]::new()
    $setup = Join-Path $Root 'scripts\setup_project.tcl'
    if (-not (Test-Path -LiteralPath $setup)) {
        $violations.Add("missing setup script: $setup")
    }
    elseif ((Get-Content -LiteralPath $setup -Raw) -match '(?i)project_v2') {
        $violations.Add("project_v2 reference in $setup")
    }

    $rtlRoot = [System.IO.Path]::GetFullPath((Join-Path $Root 'src\rtl'))
    $rtlPrefix = $rtlRoot.TrimEnd('\') + '\'
    $testbench = [System.IO.Path]::GetFullPath((Join-Path $Root 'sim\tb_hqc_kem_area.sv'))
    $filelists = Get-ChildItem -LiteralPath (Join-Path $Root 'sim') -Recurse -Filter '*.f' -File -ErrorAction SilentlyContinue
    if (-not $filelists) { $violations.Add('no production filelists found under sim') }
    foreach ($filelist in $filelists) {
        foreach ($rawLine in Get-Content -LiteralPath $filelist.FullName) {
            $line = $rawLine.Trim()
            if (-not $line -or $line.StartsWith('#') -or $line.StartsWith('//') -or $line.StartsWith('+') -or $line.StartsWith('-')) { continue }
            if ($line -match '(?i)project_v2') {
                $violations.Add("project_v2 reference in $($filelist.FullName): $line")
                continue
            }
            $resolved = [System.IO.Path]::GetFullPath((Join-Path $filelist.DirectoryName $line))
            if (-not ($resolved.StartsWith($rtlPrefix, [System.StringComparison]::OrdinalIgnoreCase) -or
                      $resolved.Equals($testbench, [System.StringComparison]::OrdinalIgnoreCase))) {
                $violations.Add("production filelist path outside src/rtl: $($filelist.FullName): $line")
            }
        }
    }
    return $violations
}

try {
    New-Item -ItemType Directory -Force -Path $ReportRoot | Out-Null

    $provenance = Test-SourceProvenance -Root $ProjectRoot
    Add-Gate -Name 'PROVENANCE' -Passed ($provenance.Count -eq 0) -Detail $(if ($provenance.Count) { $provenance -join ' | ' } else { 'project_v1 sources only' })

    $sim = Read-RequiredText (Join-Path $ReportRoot 'modelsim\simulation.log')
    $utilPath = Join-Path $ReportRoot 'post_route_utilization.rpt'
    if (-not (Test-Path -LiteralPath $utilPath)) { $utilPath = Join-Path $ReportRoot 'post_synth_utilization.rpt' }
    $timingPath = Join-Path $ReportRoot 'post_route_timing.rpt'
    if (-not (Test-Path -LiteralPath $timingPath)) { $timingPath = Join-Path $ReportRoot 'post_synth_timing.rpt' }
    $util = Read-RequiredText $utilPath
    $resource = Read-RequiredText (Join-Path $ReportRoot 'resource_gate.txt')
    $timing = Read-RequiredText $timingPath

    $keygen = Read-RequiredInt $sim @('(?i)keygen\s+cycles\s*=\s*(\d+)') 'keygen cycle count'
    $encaps = Read-RequiredInt $sim @('(?i)encaps\s+cycles\s*=\s*(\d+)') 'encaps cycle count'
    $decaps = Read-RequiredInt $sim @('(?i)decaps\s+cycles\s*=\s*(\d+)') 'decaps cycle count'
    $lut = Read-RequiredInt $util @('(?m)^\|\s*Slice LUTs\*?\s*\|\s*([\d,]+)') 'Slice LUTs'
    $dsp = Read-RequiredInt $resource @('(?i)DSP48_COUNT\s*=\s*(\d+)') 'DSP48_COUNT'
    $ramb36 = Read-RequiredInt $resource @('(?i)RAMB36_COUNT\s*=\s*(\d+)') 'RAMB36_COUNT'
    $ramb18 = Read-RequiredInt $resource @('(?i)RAMB18_COUNT\s*=\s*(\d+)') 'RAMB18_COUNT'
    $wns = Read-RequiredDouble $timing @('(?im)^WNS\s*=\s*(-?\d+(?:\.\d+)?)', '(?is)WNS\(ns\).*?^\s*\|?\s*(-?\d+(?:\.\d+)?)\s*\|?\s+(-?\d+(?:\.\d+)?)') 'WNS'
    $tns = Read-RequiredDouble $timing @('(?im)^TNS\s*=\s*(-?\d+(?:\.\d+)?)', '(?is)WNS\(ns\).*?^\s*\|?\s*-?\d+(?:\.\d+)?\s*\|?\s+(-?\d+(?:\.\d+)?)') 'TNS'
    $achievedMatch = [regex]::Match($timing, '(?im)^ACHIEVED_CLOCK_HZ\s*=\s*(\d+(?:\.\d+)?)')
    if ($achievedMatch.Success) {
        $achievedHz = [double]::Parse($achievedMatch.Groups[1].Value, $Invariant)
    } else {
        $period = Read-RequiredDouble $timing @(
            '(?im)^CLOCK_PERIOD_NS\s*=\s*(\d+(?:\.\d+)?)',
            '(?im)^\|\s*clk\s*\|\s*\{[^}]+\}\s*\|\s*(\d+(?:\.\d+)?)',
            '(?im)^\s*clk\s+\{[^}]+\}\s+(\d+(?:\.\d+)?)'
        ) 'clock period'
        $achievedHz = 1e9 / $period
    }

    $bramTiles = $ramb36 + 0.5 * $ramb18
    $keygenUs = 1e6 * $keygen / $achievedHz
    $encapsUs = 1e6 * $encaps / $achievedHz
    $decapsUs = 1e6 * $decaps / $achievedHz

    $metrics.Add("PHASE=$Phase")
    $metrics.Add("KEYGEN_CYCLES=$keygen")
    $metrics.Add("ENCAPS_CYCLES=$encaps")
    $metrics.Add("DECAPS_CYCLES=$decaps")
    $metrics.Add("KEYGEN_US=$($keygenUs.ToString('0.000000', $Invariant))")
    $metrics.Add("ENCAPS_US=$($encapsUs.ToString('0.000000', $Invariant))")
    $metrics.Add("DECAPS_US=$($decapsUs.ToString('0.000000', $Invariant))")
    $metrics.Add("ACHIEVED_CLOCK_HZ=$($achievedHz.ToString('0.###', $Invariant))")
    $metrics.Add("SLICE_LUTS=$lut")
    $metrics.Add("RAMB36_COUNT=$ramb36")
    $metrics.Add("RAMB18_COUNT=$ramb18")
    $metrics.Add("BRAM_TILES=$($bramTiles.ToString('0.###', $Invariant))")
    $metrics.Add("DSP48_COUNT=$dsp")
    $metrics.Add("WNS_NS=$($wns.ToString('0.000', $Invariant))")
    $metrics.Add("TNS_NS=$($tns.ToString('0.000', $Invariant))")

    Add-Gate -Name 'KEYGEN_CYCLES' -Passed ($keygen -lt 5850) -Detail "cycles=$keygen, required <5850"
    Add-Gate -Name 'KEYGEN_LATENCY' -Passed ($keygenUs -lt 39.0) -Detail "us=$($keygenUs.ToString('0.000000', $Invariant)), required <39.000000"
    Add-Gate -Name 'ENCAPS_CYCLES' -Passed ($encaps -lt 12300) -Detail "cycles=$encaps, required <12300"
    Add-Gate -Name 'ENCAPS_LATENCY' -Passed ($encapsUs -lt 82.0) -Detail "us=$($encapsUs.ToString('0.000000', $Invariant)), required <82.000000"
    Add-Gate -Name 'DECAPS_CYCLES' -Passed ($decaps -lt 19200) -Detail "cycles=$decaps, required <19200"
    Add-Gate -Name 'DECAPS_LATENCY' -Passed ($decapsUs -lt 128.0) -Detail "us=$($decapsUs.ToString('0.000000', $Invariant)), required <128.000000"
    Add-Gate -Name 'DSP48' -Passed ($dsp -eq 0) -Detail "count=$dsp, required 0"
    Add-Gate -Name 'WNS' -Passed ($wns -ge 0.0) -Detail "ns=$($wns.ToString('0.000', $Invariant)), required >=0.000"
    Add-Gate -Name 'TNS' -Passed ($tns -eq 0.0) -Detail "ns=$($tns.ToString('0.000', $Invariant)), required 0.000"
    if ($Phase -eq 'B') {
        Add-Gate -Name 'SLICE_LUTS' -Passed ($lut -lt 20000) -Detail "count=$lut, required <20000"
        Add-Gate -Name 'BRAM_TILES' -Passed ($bramTiles -le 28.0) -Detail "tiles=$($bramTiles.ToString('0.###', $Invariant)), required <=28.000"
    }

    $gateEvaluated = $true
    $status = if ($errors.Count) { 'FAIL' } else { 'PASS' }
    @($metrics) + @($results) + "STATUS=$status" | Set-Content -LiteralPath $Output -Encoding ascii
    Get-Content -LiteralPath $Output
    if ($errors.Count) {
        $global:LASTEXITCODE = 1
        throw ($errors -join '; ')
    }
    $global:LASTEXITCODE = 0
}
catch {
    if ($gateEvaluated) { throw }
    $status = if ($errors.Count) { 'FAIL' } else { 'FAIL' }
    if (-not (Test-Path -LiteralPath $ReportRoot)) { New-Item -ItemType Directory -Force -Path $ReportRoot | Out-Null }
    @($metrics) + @($results) + "REPORT_PARSE=FAIL $($_.Exception.Message)" + "STATUS=$status" | Set-Content -LiteralPath $Output -Encoding ascii
    Get-Content -LiteralPath $Output
    $global:LASTEXITCODE = 1
    throw
}
