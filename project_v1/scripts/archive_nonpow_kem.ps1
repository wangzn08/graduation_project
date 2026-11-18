param([Parameter(Mandatory=$true)][ValidateSet('three','six','sixearly','sixpacked','sixhostlocal','sixkeep','sixpackedkeep','quadreg','quadready','sixgf','sixpayload','sixuncond','sixeager','sixspongekeep','fold2')][string]$Tag)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$native=@(Get-ChildItem "$root/reports/l8_window" -Directory | Where-Object Name -match ("_$Tag"+'$'))
$sim=@(Get-ChildItem "$root/reports/modelsim" -Recurse -Directory -Filter "run_$Tag")
if($native.Count -ne 1 -or $sim.Count -ne 1){throw 'Need one native build and one regression'}
$summary=Get-Content (Join-Path $sim[0].FullName 'multikem_summary.txt') -Raw
if($summary -notmatch '(?m)^CASES=10\s*$' -or $summary -notmatch '(?m)^STATUS=PASS\s*$'){throw 'Need the ten-case regression PASS'}
function Read-Hashes($file){
    $table=@{}
    foreach($line in Get-Content -LiteralPath $file){
        if($line -match '^([A-Fa-f0-9]{64}) (.+)$'){$table[$Matches[2]]=$Matches[1]}
    }
    return $table
}
$nativeHash=Read-Hashes (Join-Path $native[0].FullName 'rtl_sha256.txt')
$simHash=Read-Hashes (Join-Path $sim[0].FullName 'rtl_sha256.txt')
$sourceTag=switch($Tag){'sixkeep'{'six'} 'sixpackedkeep'{'sixpacked'} default{$Tag}}
$alternative=$sourceTag -in @('sixearly','sixpacked','sixhostlocal','quadreg','quadready','sixgf','sixpayload','sixeager','sixspongekeep','fold2')
$filelistTag=if($Tag -eq 'quadready'){'quadreg'}else{$sourceTag}
$filelist=Join-Path $root $(if($alternative){"sim/modelsim_filelist_kem_$filelistTag.f"}else{'sim/modelsim_filelist_kem_nonpow.f'})
$paths=@(Get-Content $filelist | Where-Object { $_.Trim() } | ForEach-Object {
    [IO.Path]::GetFullPath((Join-Path "$root/sim" $_.Trim()))
})
$extraMemory=if($Tag -in @('quadreg','quadready')){
    $clockSource=if($Tag -eq 'quadready'){'hqc_sdp_clock_quad_ready'}else{'hqc_sdp_clock_quad'}
    @('hqc_bram_sdpram',$clockSource,'hqc_vec128_sdp_phase','hqc_vec128_sdp_quad_registered')
}elseif($Tag -eq 'fold2'){
    @('hqc_bram_sdpram','hqc_sdp_clock_fold2','hqc_vec128_sdp_phase','hqc_vec128_sdp_bridge')
}else{
    $bridge=if($Tag -eq 'sixuncond'){'hqc_vec128_sdp_bridge_nonpow_uncond'}else{'hqc_vec128_sdp_bridge_nonpow'}
    @('hqc_bram_sdpram','hqc_sdp_clock','hqc_vec128_sdp_phase_nonpow',$bridge)
}
$paths+=$extraMemory |
    ForEach-Object {Join-Path $root "src/rtl/mem/$_.sv"}
$paths+=Join-Path $root 'src/rtl/sampler/hqc_fast_range_const.sv'
foreach($path in $paths | Where-Object {$_ -match '[\\/]src[\\/]rtl[\\/]'}){
    $hash=(Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash
    if($nativeHash[$path] -ne $hash -or $simHash[$path] -ne $hash){throw "Source binding failed: $path"}
}
$config=Get-Content (Join-Path $native[0].FullName 'configuration.txt') -Raw
$compile=Get-Content (Join-Path $sim[0].FullName 'multikem_compile.log') -Raw
$wantThree=$Tag -eq 'three'
if($config.Contains('HQC_MUL_LANES3') -ne $wantThree -or $compile.Contains('+define+HQC_MUL_LANES3') -ne $wantThree){throw 'Lane define mismatch'}
if($Tag -in @('quadreg','quadready') -and (!$config.Contains('HQC_VECTOR_QUAD') -or !$compile.Contains('+define+HQC_VECTOR_QUAD'))){throw 'Quad define mismatch'}
if($Tag -in @('sixkeep','sixpackedkeep') -and !$config.Contains('FLATTEN_HIERARCHY=none')){throw 'Preserved-hierarchy configuration missing'}
$paths+=@($filelist,$PSCommandPath,"$PSScriptRoot/run_modelsim_multikem_$sourceTag.ps1","$PSScriptRoot/synth_${sourceTag}_kem.ps1","$PSScriptRoot/synth_${sourceTag}_kem.tcl")
if($sourceTag -in @('sixearly','sixpacked','fold2')){
    $paths+=@("$PSScriptRoot/run_modelsim_sparse_mul_$sourceTag.ps1","$root/sim/tb_sparse_mul_b128_$sourceTag.sv")
}elseif($Tag -notin @('quadreg','quadready')){
    $paths+=@("$PSScriptRoot/run_modelsim_sparse_mul_nonpow.ps1","$root/sim/tb_sparse_mul_b128_nonpow.sv")
}
$paths+=Join-Path $root 'sim/check_sparse_mul_b128_l8.c'
if($Tag -eq 'fold2'){
    $leaf=Join-Path $root 'reports/modelsim/sparse_mul_b128_l8_window_shared_vendor_ahead_sdp_faststage_fold2_simulation.log'
    $cCheck=$leaf.Replace('_simulation.log','_c_check.log')
    if((Get-Content $leaf -Raw) -notmatch 'SPARSE MUL B128 L8 TEST: PASSED' -or
       (Get-Content $cCheck -Raw) -notmatch 'OFFICIAL C SPARSE MUL L8 CHECK: PASSED \(120 cases\)'){throw 'Missing folded multiplier C PASS'}
    $paths+=@($leaf,$cCheck, "$root/src/rtl/mem/hqc_funnel_clock_balanced.sv")
    $leafDir=Join-Path $root 'sim/sparse_mul_b128_l8_window_shared_vendor_ahead_sdp_faststage_fold2_work'
    $paths+=Join-Path $leafDir 'sparse_mul_b128_l8_cases.txt'
}
if($Tag -eq 'quadready'){
    $paths+=@("$root/sim/tb_quad_ready.sv","$PSScriptRoot/run_modelsim_quad_ready.ps1","$root/reports/modelsim/quad_ready.log")
}
if($Tag -eq 'sixgf'){
    $gfLog=Join-Path $root 'reports/modelsim/gf_pair_lut_ff.log'
    if((Get-Content $gfLog -Raw) -notmatch '65536 GF falling-edge products PASSED'){throw 'Missing exhaustive GF PASS'}
    $paths+=@("$root/sim/tb_gf256_pair_lut_ff.sv","$PSScriptRoot/run_modelsim_gf_pair_lut_ff.ps1",$gfLog)
}
if($Tag -eq 'sixeager'){
    foreach($name in @('sampler_range_bitmap_eager_simulation.log','sampler_range_bitmap_eager_dense_lookahead_simulation.log')){
        $log=Join-Path $root "reports/modelsim/$name"
        $logText=Get-Content $log -Raw
        if($logText -notmatch 'SAMPLER FAST: 300/300 PASSED' -or $logText -notmatch '# Errors: 0,'){throw "Missing sampler equivalence PASS: $name"}
        $paths+=$log
    }
    $edge=Join-Path $root 'reports/modelsim/sampler_eager_edges_lookahead.log'
    if((Get-Content $edge -Raw) -notmatch 'BITMAP EDGES: 15/15 PASSED'){throw 'Missing eager boundary PASS'}
    $paths+=@($edge,"$root/sim/hqc_sampler_reference.sv","$root/sim/tb_sampler_eager.sv","$root/sim/tb_sampler_bitmap_edges.sv","$PSScriptRoot/run_modelsim_sampler_eager.ps1","$PSScriptRoot/run_modelsim_sampler_eager_edges.ps1")
    $paths+=@(Get-ChildItem "$root/sim/module_vectors/sampler" -Recurse -File | ForEach-Object FullName)
}
$paths+=@(Get-ChildItem "$root/reports/wb_anchor_vectors" -File -Filter '*.mem' | ForEach-Object FullName)
$paths+=@(Get-ChildItem "$root/golden/hqc_c_ref" -Recurse -File | ForEach-Object FullName)
$paths+=@(Get-ChildItem "$root/sim/multikem_vectors/run_$Tag" -Recurse -File | ForEach-Object FullName)
$paths+=@(Get-ChildItem $native[0].FullName -File | Where-Object Extension -in @('.rpt','.dcp','.txt') | ForEach-Object FullName)
$paths+=@(Get-ChildItem $sim[0].FullName -File | ForEach-Object FullName)
$state='POST_SYNTH_INPUT_BUNDLE_NOT_TIMING_SIGNOFF'
$period=''
$comparison=Join-Path $root 'reports/whole_kem_at/comparison.json'
if(Test-Path $comparison){
    $point=Get-Content $comparison -Raw | ConvertFrom-Json | Where-Object Tag -eq $Tag
    if($point.RouteDirectory){
        $gate=ConvertFrom-StringData (Get-Content (Join-Path $point.RouteDirectory 'route_gate.txt') -Raw)
        if($gate.TIMING_GATE -ne 'PASS'){throw 'Selected timing point is not a PASS'}
        $paths+=@(Get-ChildItem $point.RouteDirectory -File | Where-Object Extension -in @('.rpt','.dcp','.txt') | ForEach-Object FullName)
        $paths+=@("$PSScriptRoot/route_l8_window.tcl","$PSScriptRoot/postopt_area22_kem.tcl","$PSScriptRoot/retime_routed_kem.tcl","$PSScriptRoot/report_whole_kem_at.ps1")
        $state='OOC_ROUTED_STA_PASS_NOT_BOARD_IO_SIGNOFF'
        $period=$gate.PERIOD_NS
    }
}
$out=Join-Path $root "reports/identities/$Tag"
New-Item -ItemType Directory -Force $out | Out-Null
$records=foreach($path in $paths | Sort-Object -Unique){
    $relative=$path.Substring($root.Length).TrimStart([char[]]'\/')
    # Native report directory names are long; preserve the inputs under short names.
    $relative=$relative.Replace($native[0].Name,'native_build')
    $relative=$relative.Replace($sim[0].Parent.Parent.Name,'kem_regression')
    $target=Join-Path $out "project_v1/$relative"
    New-Item -ItemType Directory -Force (Split-Path $target -Parent) | Out-Null
    Copy-Item -LiteralPath $path -Destination $target
    [pscustomobject]@{Source=$path;ArchivedPath=$relative;SHA256=(Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash}
}
$records | ConvertTo-Json | Set-Content (Join-Path $out 'sha256.json') -Encoding ASCII
@("TAG=$Tag",'ACTIVE_RTL_NATIVE_AND_MODELSIM=PASS','TEN_CASES_AND_FO=PASS',"STATE=$state","PERIOD_NS=$period") |
    Set-Content (Join-Path $out 'binding.txt') -Encoding ASCII
Write-Output "PASS bound $Tag active RTL to native synthesis and ten-case ModelSim manifests: $out"
