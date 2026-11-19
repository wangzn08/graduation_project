param(
    [Parameter(Mandatory)][ValidateSet('l8earlygrp','l8earlyfact','l8earlygf','l8earlysplit')][string]$Tag,
    [ValidatePattern('^[a-z0-9_]+$')][string]$ArchiveSuffix
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$native = @(Get-ChildItem "$root/reports/l8_window" -Directory -Filter "*_${Tag}")
$sim = @(Get-ChildItem "$root/reports/modelsim" -Recurse -Directory -Filter "run_$Tag")
if ($native.Count -ne 1 -or $sim.Count -ne 1) { throw 'Expected unique synthesis and simulation reports' }
$summary = Get-Content (Join-Path $sim[0].FullName 'multikem_summary.txt') -Raw
if ($summary -notmatch '(?m)^STATUS=PASS\s*$' -or
    $summary -notmatch '(?m)^FO_REJECT_CASES=10\s*$' -or
    $summary -notmatch '(?m)^L8_EARLY_GROUP=1\s*$') { throw 'Missing complete early group regression' }
$nativeManifest = Join-Path $native[0].FullName 'rtl_sha256.txt'
$simManifest = Join-Path $sim[0].FullName 'rtl_sha256.txt'
if (Compare-Object (Get-Content $nativeManifest) (Get-Content $simManifest)) { throw 'RTL manifest mismatch' }
$config = Get-Content (Join-Path $native[0].FullName 'configuration.txt') -Raw
if ($config -notmatch '(?m)^L8_EARLY_GROUP=1\s*$') { throw 'Early group synthesis option missing' }
if ($Tag -in @('l8earlyfact','l8earlygf','l8earlysplit') -and ($config -notmatch '(?m)^RS_QUOTIENT_FACTORED=1\s*$' -or
    $summary -notmatch '(?m)^RS_QUOTIENT_FACTORED=1\s*$')) { throw 'Factored schedule option mismatch' }
if ($Tag -eq 'l8earlygf' -and ($config -notmatch '(?m)^GF_SHARED_NIBBLE=1\s*$' -or
    $summary -notmatch '(?m)^GF_SHARED_NIBBLE=1\s*$')) { throw 'Shared GF ROM option mismatch' }
if ($Tag -eq 'l8earlysplit' -and ($config -notmatch '(?m)^GF_SPLIT_MSB=1\s*$' -or
    $summary -notmatch '(?m)^GF_SPLIT_MSB=1\s*$')) { throw 'Split MSB option mismatch' }

$archiveName = if ($ArchiveSuffix) { "${Tag}_$ArchiveSuffix" } else { $Tag }
$out = Join-Path $root "reports/identities/$archiveName"
if (Test-Path $out) { throw "Evidence already frozen: $out" }
$groups = @{
    synth = $native[0].FullName
    sim = $sim[0].FullName
    vectors = (Join-Path $root "sim/multikem_vectors/run_$Tag")
}
foreach ($route in Get-ChildItem $native[0].FullName -Directory -Filter 'route_*') {
    if (Test-Path (Join-Path $route.FullName 'route_gate.txt')) { $groups[$route.Name] = $route.FullName }
}
New-Item -ItemType Directory -Path $out | Out-Null
foreach ($name in $groups.Keys) {
    $destination = Join-Path $out $name
    if ($name -eq 'vectors') {
        Copy-Item -LiteralPath $groups[$name] -Destination $destination -Recurse
    } else {
        New-Item -ItemType Directory -Path $destination | Out-Null
        Get-ChildItem -LiteralPath $groups[$name] -File |
            Copy-Item -Destination $destination
    }
}
if ($Tag -in @('l8earlyfact','l8earlygf','l8earlysplit')) {
    Copy-Item -LiteralPath "$root/reports/modelsim/quotient_schedule_factored.log" -Destination $out
}
if ($Tag -in @('l8earlygf','l8earlysplit')) {
    Copy-Item -LiteralPath "$root/reports/modelsim/gf_rom_final.log" -Destination $out
}
$records = @(Get-ChildItem $out -Recurse -File | Get-FileHash |
    Select-Object Hash,@{n='Path';e={[IO.Path]::GetRelativePath($out,$_.Path)}})
$records | Export-Csv (Join-Path $out 'sha256.csv') -NoTypeInformation -Encoding ASCII
Write-Output "Frozen $($records.Count) observations, vectors, checkpoints or manifests: $out"
