$ErrorActionPreference = 'Stop'

$Expected = '161cd4fdf6b4a5198cf40b3a1243f9f27f13e03d'
$Root = Resolve-Path (Join-Path $PSScriptRoot '..')
$Golden = Join-Path $Root 'golden\hqc_c_ref'
$Revision = Join-Path $Root 'golden\OFFICIAL_REVISION'
if (-not (Test-Path $Golden)) { throw 'Missing project-local official C oracle' }
if (-not (Test-Path $Revision)) { throw 'Missing official revision manifest' }
if ((Get-Content $Revision -First 1).Trim() -ne $Expected) { throw 'Official revision mismatch' }
$Parameters = Get-Content (Join-Path $Golden 'src\ref\hqc-1\parameters.h') -Raw
if ($Parameters -notmatch 'RS_POLY_COEFS[^\r\n]*\\\s*89\s*,') { throw 'HQC-128 RS coefficient is not 89' }

$GeneratorFiles = @(
    Get-ChildItem (Join-Path $Root 'scripts') -Filter 'generate*.ps1' -File
    Get-ChildItem (Join-Path $Root 'tools') -Filter 'gen*.c' -File
)
foreach ($GeneratorFile in $GeneratorFiles) {
    if ((Get-Content $GeneratorFile.FullName -Raw) -match 'clean_rtl') {
        throw "Vector generator still references clean_rtl: $($GeneratorFile.FullName)"
    }
}

$Report = Join-Path $Root 'reports\official_model_audit.txt'
New-Item -ItemType Directory -Force (Split-Path -Parent $Report) | Out-Null
$HashLines = Get-ChildItem $Golden -Recurse -File |
    ForEach-Object {
        $Relative = $_.FullName.Substring($Golden.Length + 1).Replace('\', '/')
        '{0}  {1}' -f (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant(), $Relative
    } |
    Sort-Object
$RecordedHashLines = @(Get-Content $Revision | Select-Object -Skip 1 | Where-Object { $_.Trim() })
if ($RecordedHashLines.Count -ne $HashLines.Count) {
    throw "Official hash manifest count mismatch: recorded=$($RecordedHashLines.Count) actual=$($HashLines.Count)"
}
for ($i = 0; $i -lt $HashLines.Count; $i++) {
    if ($RecordedHashLines[$i] -cne $HashLines[$i]) {
        throw "Official source hash mismatch at manifest line $($i + 2)"
    }
}
@(
    "OFFICIAL_REVISION=$Expected"
    "SOURCE_FILE_COUNT=$($HashLines.Count)"
    'RS_POLY_COEFS=89'
    'GENERATOR_CLEAN_RTL_REFERENCE=absent'
    'HASH_MANIFEST=verified'
    'SOURCE_SHA256:'
    $HashLines
    'STATUS=PASS'
) | Set-Content -Encoding ascii $Report
Write-Host 'STATUS=PASS'
