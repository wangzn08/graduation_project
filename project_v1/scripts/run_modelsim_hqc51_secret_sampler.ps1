$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$out=Join-Path $root 'reports/thesis_v51/secret_sampler/modelsim'
$tools='E:/modelsim/win64'
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
New-Item -ItemType Directory -Force $out | Out-Null
python -B (Join-Path $PSScriptRoot 'model_hqc51_secret_sampler.py') --vectors $out
if ($LASTEXITCODE) { throw 'Secret sampler model failed' }
$files=@('src/rtl/sampler/hqc_fast_range_const.sv','src/rtl/sampler/hqc_support2_public_scan.sv',
         'sim/hqc51_secret_sampler_ooc.sv','sim/tb_hqc51_secret_sampler.sv') |
    ForEach-Object { Join-Path $root $_ }
Push-Location $out
try {
    if (!(Test-Path work)) {
        & "$tools/vlib.exe" work
        if ($LASTEXITCODE) { throw 'Cannot create ModelSim library' }
    }
    & "$tools/vlog.exe" -sv '+define+HQC_RANGE_CSA' @files
    if ($LASTEXITCODE) { throw 'Secret sampler compile failed' }
    foreach ($limb in 0,32,64) {
        foreach ($gapped in 0,1) {
            $plusargs=@()
            if ($gapped) { $plusargs += '+gapped' }
            $path="limb_${limb}_gap_$gapped.log"
            & "$tools/vsim.exe" -c -quiet "-gLIMB_W=$limb" work.tb_hqc51_secret_sampler `
                @plusargs -do 'run -all; quit -f' -l $path
            $log=Get-Content $path -Raw
            if ($LASTEXITCODE -or $log -notmatch "SECRET SAMPLER PASS limb=$limb cases=132 .*gapped=$gapped" -or
                $log -notmatch '# Errors: 0, Warnings: 0' -or $log -match '\*\* Fatal:') {
                throw "Secret sampler regression failed for limb=$limb gapped=$gapped"
            }
        }
    }
} finally { Pop-Location }
