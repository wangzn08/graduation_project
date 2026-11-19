param([Parameter(Mandatory)][string]$ReportDirectory)
$ErrorActionPreference='Stop'
$source=(Resolve-Path -LiteralPath $ReportDirectory).Path
$out="${source}_postopt"
$tcl=Join-Path $PSScriptRoot 'postopt_codec_decode_only.tcl'
$inputManifests=@('inputs_sha256.csv','reports_sha256.csv','overlay_boundary_sha256.csv')
foreach($name in $inputManifests) {
    $manifest=Join-Path $source $name
    $entries=@(Import-Csv -LiteralPath $manifest)
    if(!$entries.Count){throw "Empty source manifest: $manifest"}
    foreach($entry in $entries) {
        if((Get-FileHash -LiteralPath $entry.Path).Hash -ne $entry.Hash){throw "Source hash mismatch: $($entry.Path)"}
    }
}
New-Item -ItemType Directory -Force $out | Out-Null
$provenance=@($PSCommandPath,$tcl)
foreach($name in ($inputManifests+@('post_route.dcp','modelsim.log'))) {
    $provenance+=Join-Path $source $name
}
Get-FileHash -LiteralPath $provenance | Select-Object Path,Hash |
    Export-Csv (Join-Path $out 'postopt_provenance_sha256.csv') -NoTypeInformation
foreach($name in 'inputs_sha256.csv','overlay_boundary_sha256.csv','modelsim.log') {
    Copy-Item -LiteralPath (Join-Path $source $name) -Destination $out
}
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source $tcl `
    -log (Join-Path $out 'implementation.log') -journal (Join-Path $out 'implementation.jou') -tclargs $out $source
if($LASTEXITCODE){throw 'Decode-only post-route physical optimization failed'}
foreach($entry in Import-Csv (Join-Path $out 'postopt_provenance_sha256.csv')) {
    if((Get-FileHash -LiteralPath $entry.Path).Hash -ne $entry.Hash){throw "Source drift: $($entry.Path)"}
}
Get-ChildItem $out -File | Where-Object Name -ne 'reports_sha256.csv' | Get-FileHash |
    Select-Object Path,Hash | Export-Csv (Join-Path $out 'reports_sha256.csv') -NoTypeInformation
