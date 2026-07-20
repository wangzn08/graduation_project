$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
$Vivado = "E:\vivado\Vivado\2022.2\bin\vivado.bat"
$env:PROCESSOR_ARCHITECTURE = "AMD64"
Push-Location $Root
try {
    & cmd.exe /d /s /c "call `"$Vivado`" -mode batch -source `"scripts\report_50mhz.tcl`" -log `"reports\report_50mhz.log`" -journal `"reports\report_50mhz.jou`""
    if ($LASTEXITCODE -ne 0) { throw "Vivado 50 MHz report failed" }
} finally { Pop-Location }
