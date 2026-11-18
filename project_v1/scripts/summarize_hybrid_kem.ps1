# Preserve native whole-KEM synthesis evidence under a short, stable report path.
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$base=Join-Path $root 'reports/l8_window'
$out=Join-Path $root 'reports/kem_hybrid_integration'
New-Item -ItemType Directory -Force $out | Out-Null
$results=@()
foreach($tag in @('hybrid_codec','hybrid_control')){
    $dirs=@(Get-ChildItem $base -Directory | Where-Object {$_.Name.EndsWith("_$tag")})
    if($dirs.Count -ne 1){throw "Ambiguous synthesis directory: $tag"}
    $dir=$dirs[0].FullName
    $row=Get-Content (Join-Path $dir 'hierarchy.rpt') | Where-Object {$_ -match '^\| hqc_kem_top\s+\|'} | Select-Object -First 1
    $f=@($row.Split('|') | ForEach-Object {$_.Trim()} | Where-Object {$_})
    if($f.Count -ne 10){throw 'Unknown hierarchy format'}
    $config=Get-Content -Raw (Join-Path $dir 'configuration.txt')
    if($config -notmatch 'DSP_COUNT=0' -or $config -notmatch 'LATCH_COUNT=0'){throw 'Primitive gate failed'}
    $dest=Join-Path $out $tag
    New-Item -ItemType Directory -Force $dest | Out-Null
    foreach($name in @('hierarchy.rpt','utilization.rpt','ram.rpt','timing.rpt','drc.rpt','configuration.txt','rtl_sha256.txt','synthesis.log')){
        Copy-Item -LiteralPath (Join-Path $dir $name) -Destination (Join-Path $dest $name) -Force
    }
    $logs=@(Get-ChildItem (Join-Path $root 'reports/modelsim') -Recurse -Filter 'multikem_case_*.log' | Where-Object {$_.Directory.Name -eq "run_$tag"})
    $normal=0; $reject=0; $bad=0
    foreach($log in $logs){
        $t=Get-Content -Raw $log.FullName
        $normal+=([regex]::Matches($t,'SIM RESULT: ALL TESTS PASSED')).Count
        $reject+=([regex]::Matches($t,'SIM RESULT: FO REJECT PASSED')).Count
        if($t -match '\*\* (Error|Fatal):'){$bad++}
    }
    $results+=[ordered]@{tag=$tag;lut=[int]$f[2];logic_lut=[int]$f[3];lutram=[int]$f[4];srl=[int]$f[5];ff=[int]$f[6];ramb36=[int]$f[7];ramb18=[int]$f[8];bram_tiles=([int]$f[7]+[int]$f[8]/2);dsp=[int]$f[9];normal_passes=$normal;reject_passes=$reject;failed_logs=$bad;kem_regression_passed=($logs.Count -eq 10 -and $normal -eq 30 -and $reject -eq 10 -and !$bad);source_directory=$dir;checkpoint_sha256=(Get-FileHash (Join-Path $dir 'post_synth.dcp') -Algorithm SHA256).Hash}
}
if(!$results[0].kem_regression_passed){throw 'Integrated KEM regression failed'}
[ordered]@{scope='Whole HQC-128, P=2, post-synthesis only; not routed timing signoff';period_ns=8;results=$results;baseline_functional_failure_disclosed=$true;git_head=(& git rev-parse HEAD)} | ConvertTo-Json -Depth 6 | Set-Content -Encoding utf8 (Join-Path $out 'comparison.json')
$results | ForEach-Object {[pscustomobject]$_} | Format-Table tag,lut,ff,bram_tiles,dsp,kem_regression_passed
