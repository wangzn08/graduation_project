param([string]$OutputDir = '')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
if (!$OutputDir) { $OutputDir = Join-Path $root 'reports/whole_kem_at' }
New-Item -ItemType Directory -Force $OutputDir | Out-Null
function Read-Resource($path, $label) {
    $content = Get-Content -LiteralPath $path -Raw
    $pattern = '(?m)^\|\s*' + [regex]::Escape($label) + '\s*\|\s*([\d.]+)\s*\|'
    $m = [regex]::Match($content, $pattern)
    if (!$m.Success) { throw "Missing resource $label in $path" }
    return [double]::Parse($m.Groups[1].Value, [cultureinfo]::InvariantCulture)
}
$rows = foreach ($tag in @('hybrid_codec','compact_codec','compact_area','oneport','oneport_raw','folded','quad','four','four_short')) {
    $dirs = @(Get-ChildItem (Join-Path $root 'reports/l8_window') -Directory | Where-Object Name -match ('_' + $tag + '$'))
    foreach ($dir in $dirs) {
        $util = Join-Path $dir.FullName 'utilization.rpt'
        if (!(Test-Path $util)) { continue }
        $runs = @(Get-ChildItem (Join-Path $root 'reports/modelsim') -Directory -Recurse -Filter "run_$tag")
        if ($runs.Count -ne 1) { continue }
        $summary = Join-Path $runs[0].FullName 'multikem_summary.txt'
        $pass = (Test-Path $summary) -and ((Get-Content $summary -Raw) -match '(?m)^STATUS=PASS\s*$')
        $cycles = @{keygen=0;encaps=0;decaps=0}
        foreach ($log in Get-ChildItem $runs[0].FullName -Filter 'multikem_case_*.log') {
            $matches = [regex]::Matches((Get-Content $log.FullName -Raw), 'ALL TESTS PASSED\s+\((keygen|encaps|decaps) cycles=(\d+)\)')
            foreach ($m in $matches) {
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
            if (!$validRoute -or $period -lt $validRoute.Period) {
                $validRoute=@{Period=$period;Path=$route.FullName}
            }
        }
        $obj=[ordered]@{Tag=$tag;FunctionalPass=$pass;LUT=$lut;FF=$ff;BRAM36Tiles=$bram;AreaProxy=$area;KeygenCycles=$cycles.keygen;EncapsCycles=$cycles.encaps;DecapsCycles=$cycles.decaps;RoutedPeriodNs=$null;KeygenUs=$null;EncapsUs=$null;DecapsUs=$null;KeygenAT=$null;EncapsAT=$null;DecapsAT=$null;ReportDirectory=$dir.FullName}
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
Write-Output 'No board I/O timing, global optimum, or power-side-channel claim.'
