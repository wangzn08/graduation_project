param([switch]$RequireIdentity)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$workspace=(Resolve-Path (Join-Path $root '..')).Path
$out=Join-Path $root 'reports/codec_comparison'
New-Item -ItemType Directory -Force $out | Out-Null
$report=Join-Path $out 'verification.json'
$culture=[Globalization.CultureInfo]::InvariantCulture
function Require([bool]$Condition,[string]$Message) {if(!$Condition) {throw $Message}}
function ReadText([string]$Path) {
    Require (Test-Path -LiteralPath $Path -PathType Leaf) "Missing evidence: $Path"
    return Get-Content -Raw -LiteralPath $Path
}
function GitBlob([string]$Path) {
    $value=& git -C $workspace hash-object -- $Path
    if($LASTEXITCODE) {throw "Cannot hash $Path"}
    return ($value -join '').Trim()
}
function SourceIdentity([string]$Variant) {
    $path=Join-Path $root "reports/$Variant/source_identity.tsv"
    if(!(Test-Path -LiteralPath $path)) {
        Require (!$RequireIdentity) "Missing synthesis source identity: $Variant"
        return [pscustomobject]@{checked=$false;files=0}
    }
    $rows=@(Import-Csv -LiteralPath $path -Delimiter "`t")
    Require ($rows.Count -ge 20) "Incomplete source identity: $Variant"
    $checkpointPath=Join-Path $root "reports/$Variant/post_route.dcp"
    Require ((Get-Item -LiteralPath $checkpointPath).LastWriteTimeUtc -ge (Get-Item -LiteralPath $path).LastWriteTimeUtc) "Checkpoint predates source identity: $Variant"
    $configPath=Join-Path $root "reports/$Variant/source_configuration.txt"
    $config=((ReadText $configPath) -split '\r?\n' | Where-Object {$_ -match '^(TOP|PART|PERIOD_NS|DEFINES)='}) -join "`n" | ConvertFrom-StringData
    Require ($config.TOP -eq 'hqc_codec_online' -and $config.PART -eq 'xc7a200tfbg484-3' -and $config.PERIOD_NS -eq '8') "Synthesis configuration differs: $Variant"
    if($Variant -eq 'codec_gao_control') {Require ($config.DEFINES -eq 'HQC_GAO_CONTROL') 'Gao control macros differ'}
    else {Require ($config.DEFINES -eq 'HQC_RANK_BUDGET HQC_DIRECT_RECOVERY') 'Direct recovery macros differ'}
    foreach($row in $rows) {
        Require ($row.role -in @('rtl','script','rom')) "Unexpected identity role: $($row.role)"
        Require ($row.git_blob -match '^[a-f0-9]{40}$') "Invalid source hash: $($row.path)"
        Require ((GitBlob $row.path) -eq $row.git_blob) "Source changed since synthesis: $($row.path)"
    }
    return [pscustomobject]@{checked=$true;files=$rows.Count}
}
function Physical([string]$Variant) {
    $dir=Join-Path $root "reports/$Variant/postopt"
    $metrics=(ReadText (Join-Path $dir 'metrics.json')) | ConvertFrom-Json
    Require ($metrics.variant -eq $Variant) "Wrong physical variant: $Variant"
    Require ($metrics.part -eq 'xc7a200tfbg484-3') "Wrong target device: $Variant"
    Require ($metrics.period_ns -eq 8) "Wrong OOC clock: $Variant"
    Require ($null -ne $metrics.wns_ns -and $null -ne $metrics.whs_ns) "Missing timing paths: $Variant"
    Require ($metrics.wns_ns -ge 0 -and $metrics.whs_ns -ge 0) "Physical timing failed: $Variant"
    Require ($metrics.dsp_primitives -eq 0 -and $metrics.latch_primitives -eq 0 -and $metrics.drc_violations -eq 0) "Primitive/DRC gate failed: $Variant"
    Require ((GitBlob (Join-Path $root "reports/$Variant/post_route.dcp")) -eq $metrics.source_checkpoint_blob) "Postopt source checkpoint changed: $Variant"
    $hier=ReadText (Join-Path $dir 'hierarchy_route.rpt')
    $row=($hier -split '\r?\n' | Where-Object {$_ -match '^\|\s*hqc_codec_online\s*\|'} | Select-Object -First 1)
    Require ($null -ne $row) "Missing hierarchy top: $Variant"
    $fields=@($row.Split('|') | ForEach-Object {$_.Trim()} | Where-Object {$_ -ne ''})
    Require ($fields.Count -eq 10 -and $fields[1] -eq '(top)') "Unexpected utilization layout: $Variant"
    $values=@($fields[2..9] | ForEach-Object {[int]::Parse($_,$culture)})
    Require ($values[7] -eq 0) "DSP utilization not zero: $Variant"
    $timing=ReadText (Join-Path $dir 'timing_route.rpt')
    $match=[regex]::Match($timing,'(?m)^\s*(?<wns>-?\d+\.\d+)\s+(?<tns>-?\d+\.\d+)\s+(?<sf>\d+)\s+\d+\s+(?<whs>-?\d+\.\d+)\s+(?<ths>-?\d+\.\d+)\s+(?<hf>\d+)\s+\d+\s+')
    Require $match.Success "Cannot read final timing summary: $Variant"
    Require ([double]::Parse($match.Groups['tns'].Value,$culture) -eq 0 -and [double]::Parse($match.Groups['ths'].Value,$culture) -eq 0 -and $match.Groups['sf'].Value -eq '0' -and $match.Groups['hf'].Value -eq '0') "TNS/THS or failing endpoints: $Variant"
    Require ([math]::Abs([double]::Parse($match.Groups['wns'].Value,$culture)-$metrics.wns_ns) -le 0.001 -and [math]::Abs([double]::Parse($match.Groups['whs'].Value,$culture)-$metrics.whs_ns) -le 0.001) "Timing evidence mismatch: $Variant"
    Require ($timing -match '(?m)^clk\s+\{[^}]+\}\s+8\.000\s+125\.000') "Clock report mismatch: $Variant"
    $route=ReadText (Join-Path $dir 'route_status.rpt')
    $routable=[regex]::Match($route,'# of routable nets\.+\s*:\s*(\d+)')
    $routed=[regex]::Match($route,'# of fully routed nets\.+\s*:\s*(\d+)')
    Require ($routable.Success -and $routed.Success -and [int]$routable.Groups[1].Value -gt 0 -and $routable.Groups[1].Value -eq $routed.Groups[1].Value) "Incomplete routing: $Variant"
    Require ($route -match '# of nets with routing errors\.+\s*:\s*0(?:\s|$)') "Routing errors: $Variant"
    Require ((ReadText (Join-Path $dir 'drc_route.rpt')) -match 'Violations found:\s*0(?:\s|$)') "DRC report failed: $Variant"
    return [pscustomobject]@{variant=$Variant;lut=$values[0];lutram=$values[2];ff=$values[4];ramb36=$values[5];ramb18=$values[6];dsp=$values[7];period_ns=8;wns_ns=$metrics.wns_ns;whs_ns=$metrics.whs_ns;fully_routed_nets=[int]$routed.Groups[1].Value;identity=(SourceIdentity $Variant)}
}
function Simulation([string]$Name,[string]$Banner) {
    $text=ReadText (Join-Path $root "reports/modelsim/$Name")
    Require ($text -match ([regex]::Escape($Banner)+': 100 encode / 100 bounded decode cases PASSED')) "Incomplete complete-codec cases: $Name"
    Require ($text -match '# Errors: 0,' -and $text -notmatch '\*\* Fatal:|Failed to open readmem') "Simulation errors: $Name"
    $counts=[regex]::Match($text,'CODEC ONLINE MAX CYCLES: ENCODE=(\d+) DECODE=(\d+)')
    $contract=[regex]::Match($text,'CODEC CONTRACT AUDIT: bounded_rejects=(\d+) C_invalid_payload_differences=(\d+)')
    Require ($counts.Success -and $contract.Success) "Missing cycle/contract evidence: $Name"
    return [pscustomobject]@{encode_clocks=[int]$counts.Groups[1].Value;decode_clocks=[int]$counts.Groups[2].Value;bounded_rejects=[int]$contract.Groups[1].Value;invalid_payload_differences=[int]$contract.Groups[2].Value}
}
try {
    $baseline=Physical 'codec_gao_control'
    $candidate=Physical 'codec_online_direct_v3'
    $baseSim=Simulation 'codec_gao_control.log' 'CODEC GAO CONTROL'
    $candidateSim=Simulation 'codec_online_ranked_direct.log' 'CODEC ONLINE EXPERIMENT'
    foreach($item in @(@('rs_gao_full.log','RS GAO'),@('rs_online_full_ranked_direct.log','RS ONLINE'))) {
        $text=ReadText (Join-Path $root "reports/modelsim/$($item[0])")
        Require ($text -match ([regex]::Escape($item[1])+': 4900 bounded C/Gao-checked frames PASSED') -and $text -match '# Errors: 0,') "Full RS corpus incomplete: $($item[0])"
    }
    $directLog=ReadText (Join-Path $root 'reports/modelsim/rs_online_full_ranked_direct.log')
    Require ($directLog -match 'RS DIRECT INTERMEDIATES: N=151900 F=78400 R=73500 PASSED' -and $directLog -match 'RS DIRECT DEGREE COVERAGE: ffff') 'Direct intermediate/degree checks incomplete'
    $calendar=ReadText (Join-Path $root 'reports/rs_wb_direct_schedule.txt')
    Require ($calendar -match 'DIRECT SCHEDULE: 4900 bounded comparisons PASSED clocks=249 F_bypasses=16 GF_units=4' -and $calendar -match 'DIRECT PORT CHECKER: 12/12 negative cases and positive F bypass PASSED') 'Direct port calendar/checker incomplete'
    Require ($candidateSim.encode_clocks -eq $baseSim.encode_clocks) 'Encoding control differs'
    Require ($candidateSim.bounded_rejects -gt 0 -and $candidateSim.bounded_rejects -eq $baseSim.bounded_rejects -and $candidateSim.invalid_payload_differences -eq $baseSim.invalid_payload_differences) 'Invalid-input contract audit differs'
    Require ($candidate.lut -le 6480 -and $candidateSim.decode_clocks -le 1600) 'Initial complete-codec milestone failed'
    $baseLatency=$baseSim.decode_clocks*$baseline.period_ns
    $candidateLatency=$candidateSim.decode_clocks*$candidate.period_ns
    $latencyWin=1.0-$candidateLatency/$baseLatency
    $areaWin=1.0-$candidate.lut/$baseline.lut
    Require (($latencyWin -ge 0.15 -and $candidate.lut -le $baseline.lut) -or ($areaWin -ge 0.20 -and $candidateLatency -le $baseLatency)) 'Combined research target failed'
    $goldenChanges=@(& git -C $workspace diff --name-only HEAD -- project_v1/golden/hqc_c_ref)
    if($LASTEXITCODE) {throw 'Golden-source audit command failed'}
    Require ($goldenChanges.Count -eq 0) 'Golden C reference has local edits'
    $files=@('reports/modelsim/codec_gao_control.log','reports/modelsim/codec_online_ranked_direct.log',
        'reports/modelsim/rs_gao_full.log','reports/modelsim/rs_online_full_ranked_direct.log',
        'reports/rs_wb_direct_schedule.txt','reports/wb_anchor_vectors/expected_direct_n.mem',
        'reports/wb_anchor_vectors/expected_direct_f.mem','reports/wb_anchor_vectors/expected_direct_r.mem',
        'sim/rs_wb_direct_schedule.h','sim/rs_wb_direct_recover.h')
    $hashes=@($files | ForEach-Object {[pscustomobject]@{path=$_;sha256=(Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $root $_)).Hash}})
    $head=(& git -C $workspace rev-parse HEAD).Trim()
    $result=[ordered]@{numeric_gates_passed=$true;complete_evidence=($baseline.identity.checked -and $candidate.identity.checked);generated_utc=[DateTime]::UtcNow.ToString('o');git_head=$head;scope='Independent bounded RS/RM codec; OOC register timing only; no production KEM integration';baseline=$baseline;candidate=$candidate;baseline_sim=$baseSim;candidate_sim=$candidateSim;latency_reduction=$latencyWin;lut_reduction=$areaWin;invalid_payload_c_equivalent=($candidateSim.invalid_payload_differences -eq 0);evidence_hashes=$hashes}
    $result | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $report -Encoding UTF8
    Write-Output ('CODEC COMPARISON: clocks {0} -> {1}; LUT {2} -> {3}; latency reduction {4:P2}; LUT reduction {5:P2}' -f $baseSim.decode_clocks,$candidateSim.decode_clocks,$baseline.lut,$candidate.lut,$latencyWin,$areaWin)
    Write-Output "SOURCE IDENTITY CHECKED: $($result.complete_evidence)"
} catch {
    [ordered]@{numeric_gates_passed=$false;complete_evidence=$false;generated_utc=[DateTime]::UtcNow.ToString('o');error=$_.Exception.Message} |
        ConvertTo-Json | Set-Content -LiteralPath $report -Encoding UTF8
    throw
}
