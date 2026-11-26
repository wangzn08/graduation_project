param([ValidateSet(32,128)][int]$Width=32)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$tools='E:/modelsim/win64'
$out=Join-Path $root "reports/thesis_v51/modelsim_dense_shared_w$Width"
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$files='hqc51_dense_leaf_probe.sv','hqc51_dense_shared_tile.sv','tb_hqc51_dense_shared_tile.sv' |
    ForEach-Object { Join-Path $root "sim/$_" }
New-Item -ItemType Directory -Force $out | Out-Null
Push-Location $out
try {
    if (!(Test-Path work)) {
        & "$tools/vlib.exe" work
        if ($LASTEXITCODE) { throw 'Cannot create tile probe library' }
    }
    & "$tools/vlog.exe" -sv @files
    if ($LASTEXITCODE) { throw 'Tile compile failed' }
    & "$tools/vsim.exe" -c -quiet "-gW=$Width" work.tb_hqc51_dense_shared_tile -do 'run -all; quit -f' -l tile.log
    $r=Get-Content tile.log -Raw
    $stages=4+[int][Math]::Log($Width/16,2)
    if ($LASTEXITCODE -or $r -notmatch "HQC51 SHARED TILE PASS: 1024 cases, chunk=$Width stages=$stages II=3" -or
        $r -notmatch '# Errors: 0,') { throw 'Shared tile comparison failed' }
} finally { Pop-Location }
