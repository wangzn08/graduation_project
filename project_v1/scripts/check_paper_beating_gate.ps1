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

function Add-Gate([string]$Name, [bool]$Passed, [string]$Detail) {
    $status = if ($Passed) { 'PASS' } else { 'FAIL' }
    $results.Add("$Name=$status $Detail")
    if (-not $Passed) { $errors.Add("${Name}: $Detail") }
}

function Complete-Gate {
    New-Item -ItemType Directory -Force -Path $ReportRoot | Out-Null
    $status = if ($errors.Count) { 'FAIL' } else { 'PASS' }
    @($metrics) + @($results) + "STATUS=$status" | Set-Content -LiteralPath $Output -Encoding ascii
    Get-Content -LiteralPath $Output
    $global:LASTEXITCODE = if ($errors.Count) { 1 } else { 0 }
}

function Read-RequiredText([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { throw "Missing report: $Path" }
    Get-Content -LiteralPath $Path -Raw
}

function Read-UniqueValue([string]$Text, [string]$Name, [string]$Pattern = '(.+)') {
    $escaped = [regex]::Escape($Name)
    $matches = [regex]::Matches($Text, "(?im)^\s*$escaped\s*=\s*$Pattern\s*$")
    if ($matches.Count -ne 1) { throw "Expected exactly one $Name metric, found $($matches.Count)" }
    $matches[0].Groups[1].Value.Trim()
}

function Read-UniqueIntMetric([string]$Text, [string]$Name) {
    [int](Read-UniqueValue -Text $Text -Name $Name -Pattern '(\d+)')
}

function Read-UniqueDoubleMetric([string]$Text, [string]$Name) {
    [double]::Parse((Read-UniqueValue -Text $Text -Name $Name -Pattern '(-?\d+(?:\.\d+)?)'), $Invariant)
}

function Read-SuccessCycle([string]$Text, [string]$Operation) {
    $escaped = [regex]::Escape($Operation)
    $matches = [regex]::Matches($Text, "(?im)^\s*(?:#\s*)?SIM RESULT:\s+ALL TESTS PASSED\s+\(\s*$escaped\s+cycles\s*=\s*(\d+)\s*\)\s*$")
    if ($matches.Count -ne 1) { throw "Expected exactly one successful $Operation cycle signature, found $($matches.Count)" }
    [int]$matches[0].Groups[1].Value
}

function Read-TimingMetric([string]$Text, [string]$Name, [int]$Group) {
    $direct = [regex]::Matches($Text, "(?im)^\s*$([regex]::Escape($Name))\s*=\s*(-?\d+(?:\.\d+)?)\s*$")
    if ($direct.Count -eq 1) { return [double]::Parse($direct[0].Groups[1].Value, $Invariant) }
    if ($direct.Count -gt 1) { throw "Expected exactly one $Name timing metric, found $($direct.Count)" }
    $summary = [regex]::Match($Text, '(?ims)WNS\(ns\).*?^\s*\|?\s*(-?\d+(?:\.\d+)?)\s*\|?\s+(-?\d+(?:\.\d+)?)')
    if (-not $summary.Success) { throw "Unable to parse $Name" }
    [double]::Parse($summary.Groups[$Group].Value, $Invariant)
}

function Test-SourcePath([string]$Path, [string]$RtlRoot, [string]$Testbench) {
    $rtlPrefix = $RtlRoot.TrimEnd('\') + '\'
    $Path.Equals($RtlRoot, [System.StringComparison]::OrdinalIgnoreCase) -or
    $Path.StartsWith($rtlPrefix, [System.StringComparison]::OrdinalIgnoreCase) -or
    $Path.Equals($Testbench, [System.StringComparison]::OrdinalIgnoreCase)
}

function Read-ManifestValues([string]$Text, [string]$Name) {
    $escaped = [regex]::Escape($Name)
    @([regex]::Matches($Text, "(?im)^\s*$escaped\s*=\s*(.+?)\s*$") | ForEach-Object { $_.Groups[1].Value.Trim() })
}

function Test-SourceProvenance([string]$Root, [string]$ManifestPath) {
    $violations = [System.Collections.Generic.List[string]]::new()
    $rtlRoot = [System.IO.Path]::GetFullPath((Join-Path $Root 'src\rtl'))
    $testbench = [System.IO.Path]::GetFullPath((Join-Path $Root 'sim\tb_hqc_kem_area.sv'))
    $setup = Join-Path $Root 'scripts\setup_project.tcl'
    if (-not (Test-Path -LiteralPath $setup)) {
        $violations.Add("missing setup script: $setup")
    } else {
        $setupText = Get-Content -LiteralPath $setup -Raw
        if ($setupText -match '(?i)project_v2') { $violations.Add("project_v2 reference in $setup") }
    }

    $visited = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    function Visit-Filelist([string]$Filelist) {
        $resolvedFilelist = [System.IO.Path]::GetFullPath($Filelist)
        if (-not $visited.Add($resolvedFilelist)) { return }
        if (-not (Test-Path -LiteralPath $resolvedFilelist)) {
            $violations.Add("missing filelist: $resolvedFilelist")
            return
        }
        foreach ($rawLine in Get-Content -LiteralPath $resolvedFilelist) {
            $line = $rawLine.Trim()
            if (-not $line -or $line.StartsWith('#') -or $line.StartsWith('//')) { continue }
            if ($line -match '(?i)project_v2') {
                $violations.Add("project_v2 reference in ${resolvedFilelist}: $line")
                continue
            }
            $option = [regex]::Match($line, '^-(\S+)\s+(.+)$')
            if ($option.Success) {
                $name = $option.Groups[1].Value
                $value = $option.Groups[2].Value.Trim().Trim('"')
                $target = [System.IO.Path]::GetFullPath((Join-Path (Split-Path -Parent $resolvedFilelist) $value))
                if ($name -eq 'f') {
                    if (-not $target.StartsWith($Root.TrimEnd('\') + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
                        $violations.Add("filelist include outside project_v1: ${resolvedFilelist}: $line")
                    } else {
                        Visit-Filelist $target
                    }
                } elseif ($name -eq 'v' -and -not (Test-SourcePath -Path $target -RtlRoot $rtlRoot -Testbench $testbench)) {
                    $violations.Add("filelist source path outside src/rtl: ${resolvedFilelist}: $line")
                } elseif ($name -ne 'v') {
                    $violations.Add("unrecognized filelist option in ${resolvedFilelist}: $line")
                }
                continue
            }
            if ($line.StartsWith('-') -or $line.StartsWith('+')) {
                $violations.Add("unrecognized filelist option in ${resolvedFilelist}: $line")
                continue
            }
            $target = [System.IO.Path]::GetFullPath((Join-Path (Split-Path -Parent $resolvedFilelist) $line.Trim('"')))
            if (-not (Test-SourcePath -Path $target -RtlRoot $rtlRoot -Testbench $testbench)) {
                $violations.Add("filelist source path outside src/rtl: ${resolvedFilelist}: $line")
            }
        }
    }

    $filelists = Get-ChildItem -LiteralPath (Join-Path $Root 'sim') -Recurse -Filter '*.f' -File -ErrorAction SilentlyContinue
    if (-not $filelists) { $violations.Add('no production filelists found under sim') }
    foreach ($filelist in $filelists) { Visit-Filelist $filelist.FullName }

    if (-not (Test-Path -LiteralPath $ManifestPath)) {
        $violations.Add("missing source provenance manifest: $ManifestPath")
        return $violations
    }

    $manifest = Get-Content -LiteralPath $ManifestPath -Raw
    $expectedSetupHash = (Get-FileHash -LiteralPath $setup -Algorithm SHA256).Hash
    $manifestSetupHash = @(Read-ManifestValues -Text $manifest -Name 'SETUP_SHA256')
    if ($manifestSetupHash.Count -ne 1 -or -not $manifestSetupHash[0].Equals($expectedSetupHash, [System.StringComparison]::OrdinalIgnoreCase)) {
        $violations.Add("setup SHA256 does not match current setup script: $ManifestPath")
    }
    $manifestRoot = @(Read-ManifestValues -Text $manifest -Name 'PROJECT_ROOT')
    if ($manifestRoot.Count -ne 1) {
        $violations.Add("expected exactly one PROJECT_ROOT in $ManifestPath")
    } else {
        try {
            if (-not ([System.IO.Path]::GetFullPath($manifestRoot[0]).Equals($Root, [System.StringComparison]::OrdinalIgnoreCase))) {
                $violations.Add("manifest project root differs from ProjectRoot: $($manifestRoot[0])")
            }
        } catch {
            $violations.Add("invalid manifest project root: $($manifestRoot[0])")
        }
    }
    $manifestTop = @(Read-ManifestValues -Text $manifest -Name 'TOP')
    if ($manifestTop.Count -ne 1 -or $manifestTop[0] -ne 'hqc_kem_top') {
        $violations.Add("manifest selected top is not hqc_kem_top: $($manifestTop -join ',')")
    }
    $sources = @(Read-ManifestValues -Text $manifest -Name 'SOURCE')
    if ($sources.Count -eq 0) { $violations.Add("manifest contains no sources_1 files: $ManifestPath") }
    foreach ($source in $sources) {
        try {
            $sourcePath = [System.IO.Path]::GetFullPath($source)
            if (-not (Test-SourcePath -Path $sourcePath -RtlRoot $rtlRoot -Testbench '')) {
                $violations.Add("manifest sources_1 path outside src/rtl: $sourcePath")
            }
        } catch {
            $violations.Add("invalid manifest sources_1 path: $source")
        }
    }
    $constraints = @(Read-ManifestValues -Text $manifest -Name 'CONSTRAINT')
    $expectedConstraint = [System.IO.Path]::GetFullPath((Join-Path $Root 'constraints\hqc_kem_top.xdc'))
    if ($constraints.Count -ne 1) {
        $violations.Add("manifest must contain exactly one constrs_1 file: $ManifestPath")
    } else {
        try {
            if (-not ([System.IO.Path]::GetFullPath($constraints[0]).Equals($expectedConstraint, [System.StringComparison]::OrdinalIgnoreCase))) {
                $violations.Add("manifest constraint is not project-local hqc_kem_top.xdc: $($constraints[0])")
            }
        } catch {
            $violations.Add("invalid manifest constrs_1 path: $($constraints[0])")
        }
    }
    $violations
}

function Read-ReportIdentity([string]$Path) {
    $text = Read-RequiredText $Path
    [pscustomobject]@{
        Id = Read-UniqueValue -Text $text -Name 'REPORT_ID' -Pattern '(\S+)'
        Top = Read-UniqueValue -Text $text -Name 'TOP' -Pattern '(\S+)'
        Stage = Read-UniqueValue -Text $text -Name 'COMPLETED_STAGE' -Pattern '(\S+)'
    }
}

function Test-ComponentIdentity([string]$Text, [string]$Label, $Identity) {
    try {
        $id = Read-UniqueValue -Text $Text -Name 'HQC_REPORT_ID' -Pattern '(\S+)'
        $top = Read-UniqueValue -Text $Text -Name 'HQC_TOP' -Pattern '(\S+)'
        $stage = Read-UniqueValue -Text $Text -Name 'HQC_STAGE' -Pattern '(\S+)'
        if ($id -ne $Identity.Id -or $top -ne $Identity.Top -or $stage -ne $Identity.Stage) {
            return "$Label identity does not match report identity"
        }
    } catch {
        return "$Label identity missing or ambiguous: $($_.Exception.Message)"
    }
    $null
}

try {
    $provenance = Test-SourceProvenance -Root $ProjectRoot -ManifestPath (Join-Path $ReportRoot 'source_provenance_manifest.txt')
    Add-Gate -Name 'PROVENANCE' -Passed ($provenance.Count -eq 0) -Detail $(if ($provenance.Count) { $provenance -join ' | ' } else { 'project_v1 sources only' })

    $identity = Read-ReportIdentity (Join-Path $ReportRoot 'paper_beating_report_identity.txt')
    $validStages = @('synth', 'route', 'route_physopt')
    $identityPass = $identity.Top -eq 'hqc_kem_top' -and
                    $identity.Stage -in $validStages
    Add-Gate -Name 'REPORT_IDENTITY' -Passed $identityPass -Detail "top=$($identity.Top), stage=$($identity.Stage), id=$($identity.Id)"
    if ($identity.Stage -notin $validStages) { throw "Unsupported completed stage: $($identity.Stage)" }

    $prefix = switch ($identity.Stage) {
        'route' { 'post_route' }
        'route_physopt' { 'post_route_physopt' }
        default { 'post_synth' }
    }
    $utilPath = Join-Path $ReportRoot "$prefix`_utilization.rpt"
    $timingPath = Join-Path $ReportRoot "$prefix`_timing.rpt"
    $resourcePath = Join-Path $ReportRoot 'resource_gate.txt'
    $simPath = Join-Path $ReportRoot 'modelsim\simulation.log'
    $util = Read-RequiredText $utilPath
    $timing = Read-RequiredText $timingPath
    $resource = Read-RequiredText $resourcePath
    $sim = Read-RequiredText $simPath

    $coherence = [System.Collections.Generic.List[string]]::new()
    if ($identity.Stage -eq 'synth' -and
        ((Test-Path (Join-Path $ReportRoot 'post_route_utilization.rpt')) -or
         (Test-Path (Join-Path $ReportRoot 'post_route_timing.rpt')) -or
         (Test-Path (Join-Path $ReportRoot 'post_route_physopt_utilization.rpt')) -or
         (Test-Path (Join-Path $ReportRoot 'post_route_physopt_timing.rpt')))) {
        $coherence.Add('stale route reports present after synth-only identity')
    }
    if ($identity.Stage -eq 'route' -and
        ((Test-Path (Join-Path $ReportRoot 'post_route_physopt_utilization.rpt')) -or
         (Test-Path (Join-Path $ReportRoot 'post_route_physopt_timing.rpt')))) {
        $coherence.Add('stale phys-opt reports present after route identity')
    }
    foreach ($component in @(
        @{ Label = 'utilization'; Text = $util },
        @{ Label = 'timing'; Text = $timing },
        @{ Label = 'resource'; Text = $resource }
    )) {
        $mismatch = Test-ComponentIdentity -Text $component.Text -Label $component.Label -Identity $identity
        if ($mismatch) { $coherence.Add($mismatch) }
    }
    Add-Gate -Name 'REPORT_COHERENCE' -Passed ($coherence.Count -eq 0) -Detail $(if ($coherence.Count) { $coherence -join ' | ' } else { "stage=$($identity.Stage), id=$($identity.Id)" })

    $keygen = Read-SuccessCycle -Text $sim -Operation 'keygen'
    $encaps = Read-SuccessCycle -Text $sim -Operation 'encaps'
    $decaps = Read-SuccessCycle -Text $sim -Operation 'decaps'
    $lutMatch = [regex]::Match($util, '(?m)^\|\s*Slice LUTs\*?\s*\|\s*([\d,]+)')
    if (-not $lutMatch.Success) { throw 'Unable to parse Slice LUTs' }
    $lut = [int]($lutMatch.Groups[1].Value -replace ',', '')
    $dsp = Read-UniqueIntMetric -Text $resource -Name 'DSP48_COUNT'
    $ramb36 = Read-UniqueIntMetric -Text $resource -Name 'RAMB36_COUNT'
    $ramb18 = Read-UniqueIntMetric -Text $resource -Name 'RAMB18_COUNT'
    $wns = Read-TimingMetric -Text $timing -Name 'WNS' -Group 1
    $tns = Read-TimingMetric -Text $timing -Name 'TNS' -Group 2
    $achievedHz = Read-UniqueDoubleMetric -Text $timing -Name 'ACHIEVED_CLOCK_HZ'

    $bramTiles = $ramb36 + 0.5 * $ramb18
    $keygenUs = 1e6 * $keygen / $achievedHz
    $encapsUs = 1e6 * $encaps / $achievedHz
    $decapsUs = 1e6 * $decaps / $achievedHz
    $metrics.Add("PHASE=$Phase")
    $metrics.Add("REPORT_TOP=$($identity.Top)")
    $metrics.Add("REPORT_STAGE=$($identity.Stage)")
    $metrics.Add("REPORT_ID=$($identity.Id)")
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
}
catch {
    $results.Add("REPORT_PARSE=FAIL $($_.Exception.Message)")
    $errors.Add("REPORT_PARSE: $($_.Exception.Message)")
}

Complete-Gate
