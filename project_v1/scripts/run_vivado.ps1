param(
    [switch]$SynthOnly,
    [switch]$SetupOnly,
    [switch]$RecoverOnly,
    [string]$Top = 'hqc_kem_top'
)

$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
$Vivado = "E:\vivado\Vivado\2022.2\bin\vivado.bat"
$env:PROCESSOR_ARCHITECTURE = "AMD64"
$env:HQC_RECOVER_ONLY = if ($RecoverOnly) { '1' } else { '0' }
$env:HQC_SYNTH_ONLY = if ($SynthOnly) { '1' } else { '0' }
$env:HQC_TOP = $Top
$env:HQC_SETUP_SHA256 = (Get-FileHash -LiteralPath (Join-Path $PSScriptRoot 'setup_project.tcl') -Algorithm SHA256).Hash

if (($RecoverOnly -and $SynthOnly) -or
    ($RecoverOnly -and $SetupOnly) -or
    ($SynthOnly -and $SetupOnly)) {
    throw '-SynthOnly, -SetupOnly, and -RecoverOnly are mutually exclusive'
}

function Invoke-Vivado([string]$Source, [string]$LogName) {
    Push-Location $Root
    try {
        & cmd.exe /d /s /c "call `"$Vivado`" -mode batch -source `"$Source`" -log `"reports\$LogName.log`" -journal `"reports\$LogName.jou`""
        if ($LASTEXITCODE -ne 0) { throw "Vivado failed while running $Source" }
    }
    finally { Pop-Location }
}

Invoke-Vivado -Source "scripts\setup_project.tcl" -LogName "setup_project"
& (Join-Path $PSScriptRoot 'check_vivado_source_provenance.ps1') -ExpectedTop $Top
if (-not $SetupOnly) {
    Invoke-Vivado -Source "scripts\run_vivado.tcl" -LogName "run_vivado"
}
