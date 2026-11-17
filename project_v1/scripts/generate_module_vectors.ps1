param(
    [ValidateSet('keccak','sponge','sampler','sparse_mul','codec')][string]$Mode = 'codec',
    [ValidateRange(1,10000)][int]$Cases = 100
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$golden = Join-Path $root 'golden/hqc_c_ref'
$build = Join-Path $root 'sim/module_vectors_build'
$vectors = Join-Path $root "sim/module_vectors/$Mode"
New-Item -ItemType Directory -Force $build,$vectors | Out-Null
$exe = Join-Path $build 'gen_module_vectors.exe'
$arguments = @('-std=c11','-O2','-Wall','-Wextra','-Werror')
foreach ($include in @('src/common','src/common/hqc-1','src/ref','src/ref/hqc-1','lib/fips202')) {
    $arguments += "-I$(Join-Path $golden $include)"
}
$arguments += Join-Path $root 'tools/gen_module_vectors.c'
# gen_module_vectors.c includes fips202.c directly to test its static permutation.
foreach ($source in @('src/common/code.c','src/common/crypto_memset.c',
        'src/common/fft.c','src/common/symmetric.c','src/ref/gf.c',
        'src/ref/gf2x.c','src/ref/reed_muller.c','src/ref/reed_solomon.c','src/ref/vector.c')) {
    $arguments += Join-Path $golden $source
}
$arguments += @('-o',$exe)
& C:/msys64/mingw64/bin/gcc.exe @arguments
if ($LASTEXITCODE) { throw 'Module C vector generator compilation failed' }
& $exe $Mode $vectors $Cases
if ($LASTEXITCODE) { throw 'Module C vector generation failed' }
Write-Host "GENERATED $Cases $Mode vector sets in $vectors"
