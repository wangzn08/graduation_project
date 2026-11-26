param([ValidateSet(4,8,16,32)][int]$Base=16, [ValidateSet(32,64,128,256)][int]$Width=128,
      [switch]$Toom3, [switch]$Padded96)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$tools = 'E:/modelsim/win64'
$inputWidth = $Width
$tag = if ($Width -ne 128) { "dense_leaf_w${Width}_base$Base" } elseif ($Base -eq 16) { 'dense_leaf_probe' } else { "dense_leaf_base$Base" }
$mode = 0
if ($Toom3 -or $Padded96) {
    if ($PSBoundParameters.ContainsKey('Width') -or ($Toom3 -and $Padded96)) {
        throw 'Select one fixed-width 96-bit probe without -Width'
    }
    $inputWidth = 96
    $mode = if ($Toom3) { 1 } else { 2 }
    $tag = if ($Toom3) { "dense_toom3_base$Base" } else { "dense_padded96_base$Base" }
}
$out = Join-Path $root "reports/thesis_v51/modelsim_$tag"
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
New-Item -ItemType Directory -Force $out | Out-Null
Push-Location $out
try {
    if (!(Test-Path work)) {
        & "$tools/vlib.exe" work
        if ($LASTEXITCODE) { throw 'Cannot create leaf probe library' }
    }
    & "$tools/vlog.exe" -sv (Join-Path $root 'sim/hqc51_dense_leaf_probe.sv') `
        (Join-Path $root 'sim/hqc51_dense_toom3_probe.sv') `
        (Join-Path $root 'sim/tb_hqc51_dense_leaf_probe.sv')
    if ($LASTEXITCODE) { throw 'Leaf probe compile failed' }
    & "$tools/vsim.exe" -c -quiet "-gBASE=$Base" "-gW=$inputWidth" "-gMODE=$mode" work.tb_hqc51_dense_leaf_probe -do 'run -all; quit -f' -l leaf.log
    $result = Get-Content leaf.log -Raw
    $leafWidth = if ($Toom3) { 32 } elseif ($Padded96) { 128 } else { $Width }
    $stages = 1 + [int][bool]$Toom3 + [int][Math]::Log($leafWidth/$Base,2)
    $cases = $inputWidth * $inputWidth + 1024
    if ($LASTEXITCODE -or $result -notmatch "DENSE LEAF PASS: $cases cases, width=$inputWidth base=$Base stages=$stages II=1" -or
        $result -notmatch '# Errors: 0,') { throw 'Leaf probe regression failed' }
} finally { Pop-Location }
