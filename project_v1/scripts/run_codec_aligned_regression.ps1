param([switch]$Onehot,[switch]$Hybrid)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$workspace=(Resolve-Path (Join-Path $root '..')).Path
if($Onehot -and $Hybrid){throw 'Select one candidate only'}
$prefix=if($Hybrid){'aligned_hybrid'}elseif($Onehot){'aligned_onehot'}else{'aligned'}
$variant="codec_${prefix}_v1"
$out=Join-Path $root "reports/$variant"
$manifest=Join-Path $out 'source_identity.tsv'
function Blob([string]$path){
    $value=& git -C $workspace hash-object -- $path
    if($LASTEXITCODE){throw "Cannot hash $path"}
    ($value -join '').Trim()
}
function Run([string]$script,[switch]$Stress){
    if($Stress){& (Join-Path $PSScriptRoot $script) -Stress}
    else{& (Join-Path $PSScriptRoot $script)}
    if(!$?){throw "Regression step failed: $script"}
}
$inputs=@(Import-Csv $manifest -Delimiter "`t" | ForEach-Object {$_.path})
$inputs+=@('run_codec_aligned_regression.ps1',"run_modelsim_codec_$prefix.ps1", "run_modelsim_rs_$prefix.ps1",'run_modelsim_rm_stream8_table.ps1','run_modelsim_gf_rom_final.ps1','generate_module_vectors.ps1','run_rs_gao_model.ps1') | ForEach-Object {Join-Path $PSScriptRoot $_}
$inputs+=@('tb_codec_aligned.sv','tb_rs_aligned.sv','tb_rm_stream8_table.sv','tb_gf_rom_final.sv') | ForEach-Object {Join-Path $root "sim/$_"}
$inputs+=@(& git -C $workspace ls-files project_v1/golden/hqc_c_ref tools) | Where-Object {$_ -match '\.(c|h|py)$'} | ForEach-Object {Join-Path $workspace $_}
$before=@($inputs | Sort-Object -Unique | ForEach-Object {[ordered]@{path=$_;git_blob=(Blob $_)}})
Run 'run_modelsim_gf_rom_final.ps1'
Run 'run_modelsim_rm_stream8_table.ps1'
Run "run_modelsim_rs_$prefix.ps1"
Run "run_modelsim_rs_$prefix.ps1" -Stress
Run "run_modelsim_codec_$prefix.ps1"
foreach($row in $before){if((Blob $row.path) -ne $row.git_blob){throw "Input changed during regression: $($row.path)"}}
$logs=@('gf_rom_final','rm_stream8_table',"rs_${prefix}_full","rs_${prefix}_stress","codec_$prefix") | ForEach-Object {
    $path=Join-Path $root "reports/modelsim/$_.log"
    [ordered]@{path=$path;git_blob=(Blob $path)}
}
[ordered]@{variant=$variant;inputs=$before;logs=$logs;git_head=(& git -C $workspace rev-parse HEAD);runner_blob=(Blob $PSCommandPath)} | ConvertTo-Json -Depth 5 | Set-Content -Encoding utf8 (Join-Path $out 'regression_identity.json')
Write-Host "BOUND REGRESSION PASSED: $variant"
