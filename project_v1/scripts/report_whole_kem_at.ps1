param([string]$OutputDir = '')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
if (!$OutputDir) { $OutputDir = Join-Path $root 'reports/whole_kem_at' }
New-Item -ItemType Directory -Force $OutputDir | Out-Null
function Read-Resource($path, $label) {
    $content = Get-Content -LiteralPath $path -Raw
    $pattern = '(?m)^\|\s*' + [regex]::Escape($label.TrimEnd('*')) + '\*?\s*\|\s*([\d.]+)\s*\|'
    $m = [regex]::Match($content, $pattern)
    if (!$m.Success) { throw "Missing resource $label in $path" }
    return [double]::Parse($m.Groups[1].Value, [cultureinfo]::InvariantCulture)
}
$rows = foreach ($tag in @('hybrid_codec','compact_codec','compact_area','oneport','oneport_raw','folded','quad','four','four_short','quaddual','quadreg','three','six','sixearly','sixpacked','sixhostlocal','sixkeep','sixpackedkeep','quadready','sixgf','sixpayload','sixuncond','sixeager','sixspongekeep','fold2','rsrow8fix','l8earlygrp','l8earlyfact','l8earlygf','l8earlysplit')) {
    $dirs = @(Get-ChildItem (Join-Path $root 'reports/l8_window') -Directory | Where-Object Name -match ('_' + $tag + '$'))
    foreach ($dir in $dirs) {
        $util = Join-Path $dir.FullName 'utilization.rpt'
        if (!(Test-Path $util)) { continue }
        $runs = @(Get-ChildItem (Join-Path $root 'reports/modelsim') -Directory -Recurse -Filter "run_$tag")
        if ($runs.Count -ne 1) { continue }
        $summary = Join-Path $runs[0].FullName 'multikem_summary.txt'
        $pass = (Test-Path $summary) -and ((Get-Content $summary -Raw) -match '(?m)^STATUS=PASS\s*$')
        $caseCount=0
        if(Test-Path $summary) {
            $countMatch=[regex]::Match((Get-Content $summary -Raw),'(?m)^CASES=(\d+)\s*$')
            if($countMatch.Success){ $caseCount=[int]$countMatch.Groups[1].Value }
        }
        $pass=$pass -and $caseCount -ge 10
        if ($tag -in @('l8earlygrp','l8earlyfact','l8earlygf','l8earlysplit')) {
            $nativeManifest = Join-Path $dir.FullName 'rtl_sha256.txt'
            $simManifest = Join-Path $runs[0].FullName 'rtl_sha256.txt'
            $pass = $pass -and (Test-Path $nativeManifest) -and (Test-Path $simManifest) -and
                !(Compare-Object (Get-Content $nativeManifest) (Get-Content $simManifest))
        }
        $cycles = @{keygen=0;encaps=0;decaps=0}
        for($case=0;$case -lt $caseCount;$case++) {
            $log=Join-Path $runs[0].FullName ('multikem_case_{0:D2}.log' -f $case)
            if(!(Test-Path $log)){ $pass=$false;continue }
            $logText=Get-Content $log -Raw
            $stageMatches = [regex]::Matches($logText, 'ALL TESTS PASSED\s+\((keygen|encaps|decaps) cycles=(\d+)\)')
            if($stageMatches.Count -ne 3 -or $logText -notmatch 'SIM RESULT: FO REJECT PASSED' -or $logText -notmatch '# Errors: 0,'){ $pass=$false }
            foreach ($m in $stageMatches) {
                $stage=$m.Groups[1].Value
                $cycles[$stage]=[math]::Max($cycles[$stage],[int]$m.Groups[2].Value)
            }
        }
        $lut=Read-Resource $util 'Slice LUTs*'
        $ff=Read-Resource $util 'Slice Registers'
        $bram=Read-Resource $util 'Block RAM Tile'
        # Report an explicit proxy, not physical slices or total chip area.
        $area=[math]::Max(($lut+848*$bram)/4,($ff+548*$bram)/8)
        $routes=@(Get-ChildItem $dir.FullName -Directory -Filter 'route_*')
        $validRoute=$null
        foreach ($route in $routes) {
            $gate=Join-Path $route.FullName 'route_gate.txt'
            if (!(Test-Path $gate)) { continue }
            $kv=ConvertFrom-StringData (Get-Content $gate -Raw)
            if ($kv.TIMING_GATE -ne 'PASS') { continue }
            $period=[double]::Parse($kv.PERIOD_NS,[cultureinfo]::InvariantCulture)
            $routeUtil=Join-Path $route.FullName 'utilization_route.rpt'
            $lutAtRoute=Read-Resource $routeUtil 'Slice LUTs*'
            $ffAtRoute=Read-Resource $routeUtil 'Slice Registers'
            $bramAtRoute=Read-Resource $routeUtil 'Block RAM Tile'
            $routeArea=[math]::Max(($lutAtRoute+848*$bramAtRoute)/4,($ffAtRoute+548*$bramAtRoute)/8)
            $score=$routeArea*$period
            if (!$validRoute -or $score -lt $validRoute.Score) {
                $validRoute=@{Period=$period;Path=$route.FullName;Score=$score}
            }
        }
        $obj=[ordered]@{Tag=$tag;FunctionalPass=$pass;LUT=$lut;FF=$ff;BRAM36Tiles=$bram;AreaProxy=$area;KeygenCycles=$cycles.keygen;EncapsCycles=$cycles.encaps;DecapsCycles=$cycles.decaps;RoutedPeriodNs=$null;KeygenUs=$null;EncapsUs=$null;DecapsUs=$null;KeygenAT=$null;EncapsAT=$null;DecapsAT=$null;ReportDirectory=$dir.FullName}
        foreach($field in @('RoutedLUT','RoutedFF','RoutedBRAM36Tiles','RoutedAreaProxy','RouteDirectory','KeygenLutAT','EncapsLutAT','DecapsLutAT')) { $obj[$field]=$null }
        if ($validRoute -and $pass) {
            # Use routed resources, including physical optimization changes.
            $routeUtil=Join-Path $validRoute.Path 'utilization_route.rpt'
            $rLut=Read-Resource $routeUtil 'Slice LUTs*'
            $rFf=Read-Resource $routeUtil 'Slice Registers'
            $rBram=Read-Resource $routeUtil 'Block RAM Tile'
            $rArea=[math]::Max(($rLut+848*$rBram)/4,($rFf+548*$rBram)/8)
            $obj.RoutedPeriodNs=$validRoute.Period
            foreach ($stage in @('Keygen','Encaps','Decaps')) {
                $us=$cycles[$stage.ToLower()]*$validRoute.Period/1000
                $obj["${stage}Us"]=$us
                $obj["${stage}AT"]=$rArea*$us
                $obj["${stage}LutAT"]=$rLut*$us
            }
            $obj.RoutedLUT=$rLut; $obj.RoutedFF=$rFf; $obj.RoutedBRAM36Tiles=$rBram
            $obj.RoutedAreaProxy=$rArea; $obj.RouteDirectory=$validRoute.Path
        }
        [pscustomobject]$obj
    }
}
$rows | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $OutputDir 'comparison.json') -Encoding ASCII
$rows | Export-Csv (Join-Path $OutputDir 'comparison.csv') -NoTypeInformation -Encoding ASCII
$rows | Format-Table Tag,FunctionalPass,LUT,FF,BRAM36Tiles,AreaProxy,KeygenCycles,EncapsCycles,DecapsCycles,RoutedPeriodNs -AutoSize
Write-Output 'AT is populated only for a functional PASS and a setup/hold/DSP route gate PASS.'
Write-Output 'AreaProxy=max((LUT+848*BRAM36Tiles)/4,(FF+548*BRAM36Tiles)/8); AT unit=proxy*us.'
Write-Output 'The *LutAT columns separately report routed total LUT*us, without BRAM weighting.'
Write-Output 'Within each architecture, the selected routed point minimizes AreaProxy*period among tested PASS gates.'
Write-Output 'No board I/O timing, global optimum, or power-side-channel claim.'
