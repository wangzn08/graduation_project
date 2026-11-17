param([string]$Variant='codec_stream8_prefill_v2',[switch]$RequireFinal)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$workspace=(Resolve-Path (Join-Path $root '..')).Path
$dir=Join-Path $root "reports/$Variant"
$output=Join-Path $dir 'verification.json'
function Require([bool]$condition,[string]$message) {if(!$condition) {throw $message}}
function Blob([string]$path) {
    $hash=& git -C $workspace hash-object -- $path
    if($LASTEXITCODE) {throw "Cannot hash $path"}
    return ($hash -join '').Trim()
}
try {
    $metrics=Get-Content -Raw (Join-Path $dir 'audit_metrics.json') | ConvertFrom-Json
    # Vivado names a reopened design checkpoint_post_route; verify the RTL top
    # independently against both the source configuration and hierarchy report.
    Require ($metrics.variant -eq $Variant -and $metrics.part -eq 'xc7a200tfbg484-3') 'Physical identity differs'
    Require ($metrics.period_ns -eq 8 -and $metrics.wns_ns -ge 0 -and $metrics.whs_ns -ge 0) 'Timing gate failed'
    Require ($metrics.dsp -eq 0 -and $metrics.latch -eq 0 -and $metrics.drc -eq 0) 'Primitive/DRC gate failed'
    Require ((Blob (Join-Path $dir 'post_route.dcp')) -eq $metrics.checkpoint_blob) 'Audited checkpoint changed'
    $identity=Join-Path $dir 'source_identity.tsv'
    $rows=@(Import-Csv $identity -Delimiter "`t")
    Require ($rows.Count -ge 20) 'Incomplete synthesis source manifest'
    foreach($row in $rows) {Require ((Blob $row.path) -eq $row.git_blob) "Source changed: $($row.path)"}
    Require ((Get-Item (Join-Path $dir 'post_route.dcp')).LastWriteTimeUtc -ge (Get-Item $identity).LastWriteTimeUtc) 'Stale checkpoint'
    $config=Get-Content -Raw (Join-Path $dir 'source_configuration.txt')
    Require ($config -match 'TOP=hqc_codec_stream8' -and $config -match 'DEFINES=HQC_RANK_BUDGET HQC_DIRECT_RECOVERY\r?\n') 'Synthesis macros differ'
    $hier=Get-Content -Raw (Join-Path $dir 'hierarchy_route.rpt')
    $row=($hier -split '\r?\n' | Where-Object {$_ -match '^\|\s*hqc_codec_stream8\s*\|'} | Select-Object -First 1)
    Require ($null -ne $row) 'Missing routed hierarchy top'
    $fields=@($row.Split('|') | ForEach-Object {$_.Trim()} | Where-Object {$_ -ne ''})
    $lut=[int]$fields[2]
    Require ($fields.Count -eq 10 -and $fields[1] -eq '(top)' -and [int]$fields[9] -eq 0) 'Unexpected utilization report'
    $timing=Get-Content -Raw (Join-Path $dir 'timing_route.rpt')
    Require ($timing -match 'Setup\s*:\s*0\s+Failing Endpoints[^\r\n]*Total Violation\s+0\.000ns' -and $timing -match 'Hold\s*:\s*0\s+Failing Endpoints[^\r\n]*Total Violation\s+0\.000ns') 'Timing endpoint gate failed'
    $route=Get-Content -Raw (Join-Path $dir 'route_status.rpt')
    $routable=[regex]::Match($route,'# of routable nets\.+\s*:\s*(\d+)')
    $routed=[regex]::Match($route,'# of fully routed nets\.+\s*:\s*(\d+)')
    Require ($routable.Success -and $routed.Success -and $routable.Groups[1].Value -eq $routed.Groups[1].Value -and $route -match '# of nets with routing errors\.+\s*:\s*0\s*:') 'Incomplete routing'
    $sim=Get-Content -Raw (Join-Path $root 'reports/modelsim/codec_stream8_ranked_direct.log')
    Require ($sim -match '100 encode / 100 bounded decode cases PASSED' -and $sim -match '# Errors: 0,' -and $sim -notmatch '\*\* Fatal:') 'Codec functional evidence incomplete'
    $clocks=[regex]::Match($sim,'ENCODE=(\d+) DECODE=(\d+)')
    Require $clocks.Success 'Missing clock measurements'
    $decode=[int]$clocks.Groups[2].Value
    Require ($decode -le 1300 -and $lut -lt 4861) 'Intermediate area/latency gate failed'
    $rm=Get-Content -Raw (Join-Path $root 'reports/modelsim/rm_stream8.log')
    Require ($rm -match 'RM STREAM8: 100788 cases PASSED' -and $rm -match '64 ordered frames including idle gaps PASSED' -and $rm -match '# Errors: 0,') 'Streaming RM regression incomplete'
    Require ($sim -match 'bounded_rejects=5 C_invalid_payload_differences=5') 'Invalid payload contract changed'
    $golden=@(& git -C $workspace diff --name-only HEAD -- project_v1/golden/hqc_c_ref)
    Require ($LASTEXITCODE -eq 0 -and $golden.Count -eq 0) 'Official C has local changes'
    $result=[ordered]@{milestone_passed=$true;final_goal_met=($lut -le 3000);lut=$lut;decode_clocks=$decode;encode_clocks=[int]$clocks.Groups[1].Value;physical=$metrics;source_files=$rows.Count;raw_c_invalid_payload_equivalent=$false;git_head=(& git -C $workspace rev-parse HEAD);scope='Independent bounded codec, not production KEM'}
    $result | ConvertTo-Json -Depth 5 | Set-Content -Encoding utf8 $output
    Require (!$RequireFinal -or $result.final_goal_met) "Final 3000-LUT goal not met: $lut"
    Write-Host "STREAM8 MILESTONE: LUT=$lut decode=$decode; final goal met=$($result.final_goal_met)"
} catch {
    [ordered]@{milestone_passed=$false;final_goal_met=$false;error=$_.Exception.Message} | ConvertTo-Json | Set-Content -Encoding utf8 $output
    throw
}
