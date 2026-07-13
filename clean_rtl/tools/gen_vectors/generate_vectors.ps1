param(
    [ValidateSet("kem", "keygen", "encaps", "decaps", "sparse_mul", "pke", "code", "hash", "keccak", "sha3", "xof", "sampler", "sample2", "sample3", "rs", "rs_decode", "rm", "pke_decrypt", "all")]
    [string]$Target = "kem",
    [switch]$RunModelSim,
    [switch]$KeepBuild
)

$ErrorActionPreference = "Stop"
$ToolDir = Resolve-Path $PSScriptRoot
$Root = Resolve-Path (Join-Path $ToolDir "..\\..")
$Golden = Join-Path $Root "golden\\hqc_c_ref"
$SourceDir = Join-Path $ToolDir "src"
$BuildDir = Join-Path $ToolDir "build"
$VectorDir = Join-Path $Root "tb\\vectors"
$Gcc = (Get-Command gcc -ErrorAction Stop).Source

if (-not (Test-Path (Join-Path $Golden "src\\common\\kem.c"))) { throw "HQC C reference not found: $Golden" }
New-Item -ItemType Directory -Force -Path $BuildDir, $VectorDir | Out-Null

$IncludeDirs = @(
    (Join-Path $Golden "src\\common"), (Join-Path $Golden "src\\common\\hqc-1"),
    (Join-Path $Golden "src\\ref"), (Join-Path $Golden "src\\ref\\hqc-1"),
    (Join-Path $Golden "lib\\fips202")
)
$ReferenceSources = @(
    Get-ChildItem (Join-Path $Golden "src\\common") -Filter *.c -File
    Get-ChildItem (Join-Path $Golden "src\\ref") -Filter *.c -File
    Get-Item (Join-Path $Golden "lib\\fips202\\fips202.c")
) | ForEach-Object { $_.FullName }

$Generators = @{
    keygen="gen_keygen_vectors.c"; encaps="gen_encaps_vectors.c"; decaps="gen_decaps_vectors.c"; sparse_mul="gen_mul_vectors.c"; pke="gen_pke_kg_enc_vectors.c"; code="gen_code_vectors.c"; hash="gen_hash_vectors.c"; keccak="gen_keccak_vectors.c"; sha3="gen_sha3_vectors.c"; xof="gen_xof_vectors.c"; sampler="gen_sampler_vectors.c"; sample2="gen_sample2_vectors.c"; sample3="gen_sample3_vectors.c"; rs="gen_rs_vectors.c"; rs_decode="gen_rs_decode_vectors.c"; rm="gen_rm_vectors.c"; pke_decrypt="gen_pke_decrypt_vectors.c"
}
$TargetGroups = @{ kem=@("keygen", "encaps", "decaps"); all=@($Generators.Keys | Sort-Object) }
$Selected = if ($TargetGroups.ContainsKey($Target)) { $TargetGroups[$Target] } else { @($Target) }

function Invoke-Generator([string]$Name) {
    $Source = Join-Path $SourceDir $Generators[$Name]
    if (-not (Test-Path $Source)) { throw "Generator source missing: $Source" }
    $Exe = Join-Path $BuildDir ("$Name.exe")
    $Args = @("-std=c11", "-O2", "-Wall", "-Wextra")
    foreach ($IncludeDir in $IncludeDirs) { $Args += "-I$IncludeDir" }
    $Args += $Source
    if ($Name -eq "keccak") { $Args += $ReferenceSources | Where-Object { $_ -notmatch "fips202\\fips202.c$" } }
    else { $Args += $ReferenceSources }
    $Args += @("-o", $Exe)
    & $Gcc @Args
    if ($LASTEXITCODE -ne 0) { throw "C compilation failed for $Name" }
    Push-Location $ToolDir
    try {
        & $Exe
        if ($LASTEXITCODE -ne 0) { throw "Vector generator failed: $Name" }
    }
    finally { Pop-Location }
    Write-Host "GENERATED $Name"
}

foreach ($Name in $Selected) { Invoke-Generator $Name }

if ($RunModelSim) {
    if ($Target -ne "kem") { throw "-RunModelSim is currently supported with -Target kem only" }
    & (Join-Path $Root "sim\\run_modelsim.ps1") -Target kem -PVal 2
    if ($LASTEXITCODE -ne 0) { throw "ModelSim regression failed" }
}
if (-not $KeepBuild) { Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $BuildDir }
