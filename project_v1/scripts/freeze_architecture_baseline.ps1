$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$report = Join-Path $root 'project_v1/reports/architecture_s0'
New-Item -ItemType Directory -Force $report | Out-Null
$sources = @()
foreach ($directory in @('project_v1/src/rtl','project_v1/golden/hqc_c_ref','tools')) {
    foreach ($file in Get-ChildItem -LiteralPath (Join-Path $root $directory) -Recurse -File) {
        if ($file.Extension -in @('.sv','.v','.c','.h','.py','.ps1')) {
            $sources += [ordered]@{
                path = $file.FullName.Substring($root.Length + 1).Replace('\','/')
                sha256 = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
            }
        }
    }
}
$vectors = @()
$vectorRoot = Join-Path $root 'project_v1/sim/multikem_vectors'
foreach ($file in Get-ChildItem -LiteralPath $vectorRoot -Recurse -File -Filter '*.mem') {
    $vectors += [ordered]@{
        path = $file.FullName.Substring($root.Length + 1).Replace('\','/')
        sha256 = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
    }
}
$head = git -C $root rev-parse HEAD
if ($LASTEXITCODE) { throw 'git revision lookup failed' }
$manifest = [ordered]@{
    head = $head
    timestamp_utc = [DateTime]::UtcNow.ToString('o')
    device = 'xc7a200tfbg484-3'
    generic = 'P=2 (compatibility only; actual multiplier has 8 lanes)'
    algorithm = 'HQC-128; N=17669; RS(46,16); coefficients start 89'
    cycle_scope = 'accepted start to done; excludes packet preload/output drain and RNG'
    keygen_scope = 'hqc_pke_keygen from supplied seed_pke; not complete crypto_kem_keypair including RNG and seed_kem expansion'
    sources = @($sources | Sort-Object path)
    vectors = @($vectors | Sort-Object path)
}
$manifest | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $report 'manifest.json') -Encoding ascii
Write-Host "Frozen $($sources.Count) source hashes and $($vectors.Count) vector hashes"
