# Software feasibility only. Links the existing reference without edits.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$c = Join-Path $root 'golden/hqc_c_ref/src'
$out = Join-Path $root 'sim/rs_gao_work'
$reports = Join-Path $root 'reports'
New-Item -ItemType Directory -Force $out,$reports | Out-Null
$exe = Join-Path $out 'check_rs_gao.exe'
$arguments = @('-std=c11','-O2','-Wall','-Wextra','-Werror',
    "-I$c/common","-I$c/common/hqc-1","-I$c/ref","-I$c/ref/hqc-1",
    "$root/sim/check_rs_gao.c","$c/ref/reed_solomon.c","$c/ref/gf.c",
    "$c/common/fft.c","$c/common/crypto_memset.c",'-o',$exe)
& C:/msys64/mingw64/bin/gcc.exe @arguments
if ($LASTEXITCODE) { throw 'Gao model compilation failed' }
$result = & $exe
if ($LASTEXITCODE) { throw 'Gao model/reference differential failed' }
$result | Tee-Object -FilePath (Join-Path $reports 'rs_gao_model.txt')
if (($result -join [Environment]::NewLine) -notmatch 'GAO MODEL: 4900 cases PASSED') {
    throw 'Gao model did not finish all tests'
}
