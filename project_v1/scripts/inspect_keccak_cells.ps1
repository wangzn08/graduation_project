$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
$Vivado = "E:\vivado\Vivado\2022.2\bin\vivado.bat"
$env:PROCESSOR_ARCHITECTURE = "AMD64"
Push-Location $Root
try {
    & cmd.exe /d /s /c "call `"$Vivado`" -mode batch -source `"scripts\inspect_keccak_cells.tcl`" -log `"reports\inspect_keccak_cells.log`" -journal `"reports\inspect_keccak_cells.jou`""
    if ($LASTEXITCODE -ne 0) { throw "Vivado cell inspection failed" }
}
finally { Pop-Location }
