$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$relative=@(
    'src/rtl/core/hqc_funnel8_fold2_local.sv',
    'src/rtl/mem/hqc_funnel_clock_balanced.sv',
    'src/rtl/mem/hqc_funnel_clock_piped.sv',
    'sim/hqc_funnel8_fold2_ooc.sv','sim/hqc_funnel8_parallel_ff.sv',
    'sim/hqc_funnel8_parallel_ooc.sv','sim/tb_funnel8_compare.sv',
    'scripts/run_modelsim_funnel_local.ps1','scripts/synth_funnel_local.tcl',
    'scripts/synth_funnel_parallel_ff.tcl','scripts/run_funnel_verified_comparison.ps1'
)
$before=@{}
foreach($name in $relative){$before[$name]=(Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $root $name)).Hash}
& (Join-Path $root 'scripts/run_modelsim_funnel_local.ps1')
$unitLog=Join-Path $root 'reports/modelsim/funnel_fold2_local.log'
if((Get-Content $unitLog -Raw) -notmatch 'FOLD2 10400 core beats / 8 restarts PASSED'){throw 'Missing matched functional PASS'}
foreach($variant in @('local','parallel_ff')){
    $folder=if($variant -eq 'local'){'funnel_fold2_local'}else{'funnel_parallel_ff'}
    $script=if($variant -eq 'local'){'synth_funnel_local.tcl'}else{'synth_funnel_parallel_ff.tcl'}
    $out=Join-Path $root "reports/$folder"
    New-Item -ItemType Directory -Force $out | Out-Null
    $manifest=Join-Path $out 'inputs_sha256.txt'
    $relative | ForEach-Object {"$($before[$_]) $_"} | Set-Content $manifest -Encoding ASCII
    $gatePath=Join-Path $out 'gate.txt'
    if(Test-Path -LiteralPath $gatePath){Remove-Item -LiteralPath $gatePath}
    & E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source (Join-Path $root "scripts/$script") -log (Join-Path $out 'verified_build.log') -journal (Join-Path $out 'verified_build.jou')
    $nativeExit=$LASTEXITCODE
    foreach($name in $relative){
        if((Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $root $name)).Hash -ne $before[$name]){throw "Source changed during verification: $name"}
    }
    @('SOURCE_IMMUTABLE_DURING_UNIT_AND_NATIVE_RUN=PASS','UNIT=10400_BEATS_8_RESTARTS_MATCHED_PARALLEL',"NATIVE_EXIT=$nativeExit",'SCOPE=ISOLATED_FUNNEL_NOT_KEM_NOT_BOARD_IO') |
        Set-Content (Join-Path $out 'source_identity.txt') -Encoding ASCII
    $archive=Join-Path $root "reports/identities/funnel_verified_$variant"
    $paths=@($relative | ForEach-Object {Join-Path $root $_})+@($unitLog)
    $paths+=@(Get-ChildItem -LiteralPath $out -File | Where-Object Extension -in @('.rpt','.dcp','.txt','.log') | ForEach-Object FullName)
    $records=foreach($path in $paths | Sort-Object -Unique){
        $name=$path.Substring($root.Length).TrimStart([char[]]'\/')
        $target=Join-Path $archive "project_v1/$name"
        New-Item -ItemType Directory -Force (Split-Path $target -Parent) | Out-Null
        Copy-Item -LiteralPath $path -Destination $target
        [pscustomobject]@{Source=$path;ArchivedPath=$name;SHA256=(Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash}
    }
    $records | ConvertTo-Json | Set-Content (Join-Path $archive 'sha256.json') -Encoding ASCII
    if($nativeExit -ne 0 -or !(Test-Path -LiteralPath $gatePath)){throw "Native gate failed for $variant; artifacts archived"}
    $gate=ConvertFrom-StringData (Get-Content $gatePath -Raw)
    if($gate.TIMING_GATE -ne 'PASS'){throw "Timing gate failed for $variant"}
    Write-Output "PASS VERIFIED $variant $archive"
}
