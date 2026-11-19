param(
    [Parameter(Mandatory)][ValidatePattern('^(l8early(grp|fact|gf|split)|enc5000[a-z0-9_]+)$')][string]$Tag,
    [ValidatePattern('^[a-z0-9_]+$')][string]$ArchiveSuffix
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$encCampaign = $Tag.StartsWith('enc5000', [StringComparison]::OrdinalIgnoreCase)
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
if (($encCampaign -or $Tag -in @('l8earlyfact','l8earlygf','l8earlysplit')) -and ($config -notmatch '(?m)^RS_QUOTIENT_FACTORED=1\s*$' -or
    $summary -notmatch '(?m)^RS_QUOTIENT_FACTORED=1\s*$')) { throw 'Factored schedule option mismatch' }
if ($encCampaign -and ($config -notmatch '(?m)^ENTROPY_REPLAY=1\s*$' -or
    $summary -notmatch '(?m)^ENTROPY_REPLAY=1\s*$')) { throw 'Entropy replay option mismatch' }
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
    $gate = Join-Path $route.FullName 'route_gate.txt'
    if (!(Test-Path -LiteralPath $gate)) { continue }
    if ($encCampaign) {
        $data = ConvertFrom-StringData (Get-Content -LiteralPath $gate -Raw)
        $routeInput = if ($data.POSTOPT_INPUT_ROUTE) {
            Join-Path $native[0].FullName "route_$($data.POSTOPT_INPUT_ROUTE)/post_route.dcp"
        } else { Join-Path $native[0].FullName 'post_synth.dcp' }
        $blob = git -C $root hash-object -- $routeInput
        if ($LASTEXITCODE -ne 0 -or $data.ROUTE_INPUT_BLOB -ne $blob) {
            throw "Route source checkpoint mismatch: $gate"
        }
    }
    $groups[$route.Name] = $route.FullName
}
if ($encCampaign) {
    if ($groups.Count -le 3) { throw 'No completed route to archive' }
    $rtlRoot = (Resolve-Path (Join-Path $root 'src/rtl')).Path
    $sources = foreach ($line in Get-Content $nativeManifest) {
        if ($line -notmatch '^([a-fA-F0-9]{64}) (.+)$') { throw 'Malformed RTL hash' }
        $expected = $Matches[1]
        $path = $Matches[2]
        $relative = [IO.Path]::GetRelativePath($rtlRoot, $path)
        if ($relative -match '^\.\.' -or [IO.Path]::IsPathRooted($relative)) {
            throw "Invalid RTL manifest path: $path"
        }
        $snapshot = Join-Path (Join-Path $native[0].FullName 'rtl_input_snapshot') $relative
        if (Test-Path -LiteralPath $snapshot -PathType Leaf) { $path = $snapshot }
        if ((Get-FileHash -LiteralPath $path).Hash -ne $expected) {
            throw "RTL source identity mismatch: $path"
        }
        @{ Path = $path; Relative = $relative }
    }
}
New-Item -ItemType Directory -Path $out | Out-Null
foreach ($rtl in $sources) {
    $dest = Join-Path (Join-Path $out 'verified_rtl') $rtl.Relative
    New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
    Copy-Item -LiteralPath $rtl.Path -Destination $dest
}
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
if ($Tag -eq 'enc5000prime10') {
    Copy-Item -LiteralPath "$root/reports/modelsim/sampler_range_bitmap_prime_simulation.log",
        "$root/reports/modelsim/sampler_bitmap_edges_lookahead_prime.log" -Destination $out
}
$records = @(Get-ChildItem $out -Recurse -File | Get-FileHash |
    Select-Object Hash,@{n='Path';e={[IO.Path]::GetRelativePath($out,$_.Path)}})
$records | Export-Csv (Join-Path $out 'sha256.csv') -NoTypeInformation -Encoding ASCII
Write-Output "Frozen $($records.Count) observations, vectors, checkpoints or manifests: $out"
