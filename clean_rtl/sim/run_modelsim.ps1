param(
    [ValidateSet(
        "sparse_mul", "mulp", "keccak", "sha3", "sponge", "xof",
        "sampler", "sampler_idx", "s2", "s3",
        "rs_encode", "rs_decode", "rm_encode", "rm_decode",
        "code_encode", "code_decode",
        "pke_keygen", "pke_encrypt", "pke_decrypt",
        "fo", "hash", "kem_mem", "keygen", "encaps", "decaps", "kem",
        "all"
    )]
    [string]$Target = "sparse_mul",

    [int]$PVal = 1,
    [int]$Variant = 1,
    [int]$WB = 64,
    [switch]$Gui
)

$ErrorActionPreference = "Stop"

$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
$SimDir = Resolve-Path $PSScriptRoot
$ModelSimHome = "E:\modelsim"
$ModelSimBin = Join-Path $ModelSimHome "win64"
$LicenseFile = Join-Path $ModelSimHome "LICENSE.TXT"

$env:LM_LICENSE_FILE = $LicenseFile
$env:MGLS_LICENSE_FILE = $LicenseFile
$env:PATH = "$ModelSimBin;$env:PATH"

$Targets = @{
    sparse_mul  = @{ filelist = "modelsim_filelist_rtl.f";         top = "tb_sparse_mul" }
    mulp        = @{ filelist = "modelsim_filelist_mulp.f";        top = "tb_sparse_mul_p" }
    keccak      = @{ filelist = "modelsim_filelist_keccak.f";      top = "tb_keccak" }
    sha3        = @{ filelist = "modelsim_filelist_sha3.f";        top = "tb_sha3" }
    sponge      = @{ filelist = "modelsim_filelist_sponge.f";      top = "tb_sponge" }
    xof         = @{ filelist = "modelsim_filelist_xof.f";         top = "tb_xof" }
    sampler     = @{ filelist = "modelsim_filelist_sampler.f";     top = "tb_sampler" }
    sampler_idx = @{ filelist = "modelsim_filelist_sampler_idx.f"; top = "tb_sampler_idx" }
    s2          = @{ filelist = "modelsim_filelist_s2.f";          top = "tb_sample2" }
    s3          = @{ filelist = "modelsim_filelist_s3.f";          top = "tb_sample3" }
    rs_encode   = @{ filelist = "modelsim_filelist_rs.f";          top = "tb_rs_encode" }
    rs_decode   = @{ filelist = "modelsim_filelist_rsd.f";         top = "tb_rs_decode" }
    rm_encode   = @{ filelist = "modelsim_filelist_rme.f";         top = "tb_rm_encode" }
    rm_decode   = @{ filelist = "modelsim_filelist_rmd.f";         top = "tb_rm_decode" }
    code_encode = @{ filelist = "modelsim_filelist_ce.f";          top = "tb_code_encode" }
    code_decode = @{ filelist = "modelsim_filelist_cd.f";          top = "tb_code_decode" }
    pke_keygen  = @{ filelist = "modelsim_filelist_kg.f";          top = "tb_pke_keygen" }
    pke_encrypt = @{ filelist = "modelsim_filelist_en.f";          top = "tb_pke_encrypt" }
    pke_decrypt = @{ filelist = "modelsim_filelist_pkd.f";         top = "tb_pke_decrypt" }
    fo          = @{ filelist = "modelsim_filelist_fo.f";          top = "tb_fo_select" }
    hash        = @{ filelist = "modelsim_filelist_hash.f";        top = "tb_hash" }
    kem_mem     = @{ filelist = "modelsim_filelist_kem_mem.f";     top = "tb_kem_mem" }
    keygen      = @{ filelist = "modelsim_filelist_keygen.f";      top = "tb_keygen" }
    encaps      = @{ filelist = "modelsim_filelist_encaps.f";      top = "tb_encaps" }
    decaps      = @{ filelist = "modelsim_filelist_decaps.f";      top = "tb_decaps" }
    kem         = @{ filelist = "modelsim_filelist_kem.f";         top = "tb_hqc_kem" }
}

function Invoke-Checked {
    param([string]$Exe, [string[]]$Arguments)
    & $Exe @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Exe failed with exit code $LASTEXITCODE"
    }
}

function Run-One {
    param([string]$Name)

    $Cfg = $Targets[$Name]
    $LogDir = Join-Path $Root "logs"
    New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

    Push-Location $SimDir
    try {
        if (Test-Path -LiteralPath "work") {
            Remove-Item -LiteralPath "work" -Recurse -Force
        }

        Invoke-Checked -Exe "vlib" -Arguments @("work")
        Invoke-Checked -Exe "vmap" -Arguments @("work", "work")

        $Filelist = $Cfg.filelist
        $CompileLog = Join-Path $LogDir "modelsim_${Name}_compile.log"
        $SimLog = Join-Path $LogDir "modelsim_${Name}_sim.log"

        Invoke-Checked -Exe "vlog" -Arguments @(
            "-sv",
            "-work", "work",
            "+define+PVAL=$PVal",
            "+define+VARIANT=$Variant",
            "+define+WB=$WB",
            "-f", $Filelist,
            "-l", $CompileLog
        )

        $ModeArgs = if ($Gui) { @() } else { @("-c") }
        $Do = "run -all; quit -f"
        $VsimArgs = @($ModeArgs) + @(
            "-quiet",
            "-L", "work",
            "work.$($Cfg.top)",
            "-do", $Do,
            "-l", $SimLog
        )
        Invoke-Checked -Exe "vsim" -Arguments $VsimArgs

        $LogText = Get-Content -LiteralPath $SimLog -Raw
        if ($LogText -notmatch "SIM RESULT: ALL TESTS PASSED") {
            throw "Simulation finished but pass signature was not found in $SimLog"
        }

        Write-Host "PASS $Name"
    }
    finally {
        Pop-Location
    }
}

if (-not (Test-Path -LiteralPath (Join-Path $ModelSimBin "vsim.exe"))) {
    throw "ModelSim executable not found under $ModelSimBin"
}
if (-not (Test-Path -LiteralPath $LicenseFile)) {
    throw "ModelSim license file not found: $LicenseFile"
}

if ($Target -eq "all") {
    foreach ($Name in $Targets.Keys | Sort-Object) {
        Run-One $Name
    }
}
else {
    Run-One $Target
}
