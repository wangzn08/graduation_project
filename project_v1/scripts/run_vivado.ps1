param(
    [switch]$SynthOnly,
    [string]$Top = 'hqc_kem_top'
)

$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
$Vivado = "E:\vivado\Vivado\2022.2\bin\vivado.bat"
$env:PROCESSOR_ARCHITECTURE = "AMD64"
$env:HQC_SYNTH_ONLY = if ($SynthOnly) { '1' } else { '0' }
$env:HQC_TOP = $Top

function Invoke-Vivado([string]$Source, [string]$LogName) {
    Push-Location $Root
    try {
        & cmd.exe /d /s /c "call `"$Vivado`" -mode batch -source `"$Source`" -log `"reports\$LogName.log`" -journal `"reports\$LogName.jou`""
        if ($LASTEXITCODE -ne 0) { throw "Vivado failed while running $Source" }
    }
    finally { Pop-Location }
}

Invoke-Vivado -Source "scripts\setup_project.tcl" -LogName "setup_project"
Invoke-Vivado -Source "scripts\run_vivado.tcl" -LogName "run_vivado"
