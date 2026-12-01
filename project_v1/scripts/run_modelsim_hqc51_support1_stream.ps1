param([switch]$FixedService)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$out=Join-Path $root 'reports/thesis_v51/modelsim_support1_stream'
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$files=@('src/rtl/common/hqc_kem_pkg.sv', 'src/rtl/sampler/hqc_sampler_fast.sv',
         'sim/tb_hqc51_support1_stream.sv') | ForEach-Object { Join-Path $root $_ }
$defines=@('+define+HQC51_S1_WORD_ASSEMBLY','+define+HQC_S1_PRIME_RESIDUE',
           '+define+HQC_BITMAP_LOCAL_WRITE','+define+HQC_BITMAP_LOOKAHEAD',
           '+define+HQC_KEM_DIRECT_INDEX')
if ($FixedService) {
    $out += '_fixed'
    $defines += '+define+HQC51_S1_FIXED_SERVICE'
}
New-Item -ItemType Directory -Force $out | Out-Null
Push-Location $out
try {
    if (!(Test-Path work)) {
        & E:/modelsim/win64/vlib.exe work
        if ($LASTEXITCODE) { throw 'Support1 library setup failed' }
    }
    & E:/modelsim/win64/vlog.exe -sv @defines @files
    if ($LASTEXITCODE) { throw 'Support1 compile failed' }
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_hqc51_support1_stream -l support1.log -do 'run -all; quit -f'
    $log=Get-Content support1.log -Raw
    if ($LASTEXITCODE -or $log -notmatch 'HQC51 SUPPORT1 STREAM PASS' -or
        $log -notmatch '# Errors: 0,') { throw 'Support1 stream regression failed' }
} finally { Pop-Location }
