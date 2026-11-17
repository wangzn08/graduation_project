param([switch]$Postopt,[switch]$Onehot,[switch]$Hybrid)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$workspace=(Resolve-Path (Join-Path $root '..')).Path
if($Onehot -and $Hybrid){throw 'Select one candidate only'}
$prefix=if($Hybrid){'aligned_hybrid'}elseif($Onehot){'aligned_onehot'}else{'aligned'}
$variant="codec_${prefix}_v1"
$base=Join-Path $root "reports/$variant"
$physical=if($Postopt){Join-Path $base 'postopt'}else{$base}
function Require([bool]$ok,[string]$message){if(!$ok){throw $message}}
function Blob([string]$path){
    $value=& git -C $workspace hash-object -- $path
    if($LASTEXITCODE){throw "Cannot hash $path"}
    ($value -join '').Trim()
}
function PassedLog([string]$name){
    $text=Get-Content -Raw (Join-Path $root "reports/modelsim/$name.log")
    Require ($text -match '# Errors: 0, Warnings: 0' -and $text -notmatch '\*\* (Fatal|Error):') "Failed simulation: $name"
    $text
}
try{
    $rows=@(Import-Csv (Join-Path $base 'source_identity.tsv') -Delimiter "`t")
    Require ($rows.Count -eq 22) 'Incomplete synthesis identity'
    foreach($row in $rows){Require ((Blob $row.path) -eq $row.git_blob) "Changed source: $($row.path)"}
    $regression=Get-Content -Raw (Join-Path $base 'regression_identity.json') | ConvertFrom-Json
    Require ($regression.variant -eq $variant -and $regression.logs.Count -eq 5) 'Incomplete regression identity'
    Require ($regression.runner_blob -eq (Blob (Join-Path $PSScriptRoot 'run_codec_aligned_regression.ps1'))) 'Regression runner changed'
    foreach($row in @($regression.inputs)+@($regression.logs)){Require ((Blob $row.path) -eq $row.git_blob) "Regression input/evidence changed: $($row.path)"}
    foreach($row in $rows){Require (@($regression.inputs | Where-Object {$_.path -eq $row.path -and $_.git_blob -eq $row.git_blob}).Count -eq 1) "Regression omitted synthesis input: $($row.path)"}
    Require ((Get-Item (Join-Path $physical 'post_route.dcp')).LastWriteTimeUtc -ge (Get-Item (Join-Path $base 'source_identity.tsv')).LastWriteTimeUtc) 'Stale physical checkpoint'
    $config=Get-Content -Raw (Join-Path $base 'source_configuration.txt')
    Require ($config -match 'TOP=hqc_codec_aligned\r?\nPART=xc7a200tfbg484-3\r?\nPERIOD_NS=8\r?\nDEFINES=HQC_RANK_BUDGET HQC_DIRECT_RECOVERY') 'Unexpected configuration'
    $list=@(Get-Content (Join-Path $PSScriptRoot "codec_${prefix}_sources.f"))
    Require ($list.Count -eq 15 -and !($list -match 'project_v2|top/|kem')) 'Unexpected active sources'
    $hier=Get-Content -Raw (Join-Path $physical 'hierarchy_route.rpt')
    $row=($hier -split '\r?\n' | Where-Object {$_ -match '^\|\s*hqc_codec_aligned\s*\|' } | Select-Object -First 1)
    Require ($null -ne $row) 'Missing complete-codec hierarchy'
    $fields=@($row.Split('|') | ForEach-Object {$_.Trim()} | Where-Object {$_ -ne ''})
    Require ($fields.Count -eq 10 -and $fields[1] -eq '(top)') 'Unknown utilization format'
    $lut=[int]$fields[2]; $ff=[int]$fields[6]; $b36=[int]$fields[7]; $b18=[int]$fields[8]
    Require ($lut -le 3000 -and [int]$fields[9] -eq 0) "LUT/DSP gate failed: LUT=$lut"
    $timing=Get-Content -Raw (Join-Path $physical 'timing_route.rpt')
    Require ($timing -match 'Setup\s*:\s*0\s+Failing Endpoints[^\r\n]*Total Violation\s+0\.000ns' -and $timing -match 'Hold\s*:\s*0\s+Failing Endpoints[^\r\n]*Total Violation\s+0\.000ns') 'Setup/hold endpoint gate failed'
    Require ($timing -match 'clk\s+\{0\.000\s+4\.000\}\s+8\.000') 'Clock is not 8 ns with real half-cycle paths'
    $route=Get-Content -Raw (Join-Path $physical 'route_status.rpt')
    $a=[regex]::Match($route,'# of routable nets\.+\s*:\s*(\d+)')
    $b=[regex]::Match($route,'# of fully routed nets\.+\s*:\s*(\d+)')
    Require ($a.Success -and $b.Success -and $a.Groups[1].Value -eq $b.Groups[1].Value -and $route -match '# of nets with routing errors\.+\s*:\s*0\s*:') 'Incomplete routing'
    $audit=Get-Content -Raw (Join-Path $physical 'audit_metrics.json') | ConvertFrom-Json
    Require ($audit.variant -eq $variant -and $audit.part -eq 'xc7a200tfbg484-3') 'Native physical identity differs'
    Require ($audit.period_ns -eq 8 -and $audit.wns_ns -ge 0 -and $audit.whs_ns -ge 0 -and $audit.dsp -eq 0 -and $audit.latch -eq 0 -and $audit.drc -eq 0) 'Native checkpoint audit failed'
    Require ((Blob (Join-Path $physical 'post_route.dcp')) -eq $audit.checkpoint_blob) 'Checkpoint audit is stale'
    if($Postopt){
        $identity=Get-Content -Raw (Join-Path $physical 'input_identity.txt')
        Require ($identity.Contains('SOURCE_CHECKPOINT_BLOB='+(Blob (Join-Path $base 'post_route.dcp')))) 'Postopt input changed'
        Require ($identity.Contains('POSTOPT_SCRIPT_BLOB='+(Blob (Join-Path $PSScriptRoot "postopt_codec_${prefix}.tcl")))) 'Postopt script changed'
    }
    $codec=PassedLog "codec_$prefix"
    Require ($codec -match '100 encode / 100 bounded decode cases PASSED' -and $codec -match 'ENCODE=326 DECODE=1300' -and $codec -match 'bounded_rejects=5 C_invalid_payload_differences=5') 'Codec regression/contract differs'
    $rs=PassedLog "rs_${prefix}_full"
    Require ($rs -match '4900 bounded C/Gao-checked frames PASSED' -and $rs -match 'N=151900 F=78400 R=73500 PASSED' -and $rs -match 'DEGREE COVERAGE: ffff') 'RS regression incomplete'
    $stress=PassedLog "rs_${prefix}_stress"
    Require ($stress -match '128 bounded C/Gao-checked frames PASSED') 'RS gap stress missing'
    $rm=PassedLog 'rm_stream8_table'
    Require ($rm -match '100799 cases PASSED' -and $rm -match '64 ordered frames including idle gaps PASSED') 'RM regression incomplete'
    $gf=PassedLog 'gf_rom_final'
    Require ($gf -match '65536' -and $gf -match '256' -and $gf -match 'PASSED') 'GF exhaustive regression missing'
    $golden=@(& git -C $workspace diff --name-only HEAD -- project_v1/golden/hqc_c_ref)
    Require ($LASTEXITCODE -eq 0 -and $golden.Count -eq 0) 'Golden C changed'
    $result=[ordered]@{final_goal_met=$true;lut=$lut;ff=$ff;bram36=$b36;bram18=$b18;bram_tiles=($b36+$b18/2);encode_clocks=326;decode_clocks=1300;lut_reduction_percent=[math]::Round(100*(4861-$lut)/4861,2);physical=$audit;postopt=[bool]$Postopt;source_files=$rows.Count;git_head=(& git -C $workspace rev-parse HEAD);scope='Independent complete bounded codec; not production KEM';raw_c_invalid_payload_equivalent=$false}
    $result | ConvertTo-Json -Depth 5 | Set-Content -Encoding utf8 (Join-Path $physical 'verification.json')
    Write-Host "FINAL CODEC GATE PASSED: LUT=$lut FF=$ff BRAM36=$b36 BRAM18=$b18 decode=1300"
}catch{
    [ordered]@{final_goal_met=$false;error=$_.Exception.Message} | ConvertTo-Json | Set-Content -Encoding utf8 (Join-Path $physical 'verification.json')
    throw
}
