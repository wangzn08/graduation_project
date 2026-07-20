param(
    [string]$RtlRoot = (Join-Path (Split-Path $PSScriptRoot -Parent) 'src\rtl'),
    [string]$ReportRoot = (Join-Path (Split-Path $PSScriptRoot -Parent) 'reports')
)

$ErrorActionPreference = 'Stop'
$rules = @(
    @{ Name = 'wide_keccak_input'; Pattern = 'input\s+logic\s+\[1599:0\]' },
    @{ Name = 'wide_keccak_output'; Pattern = 'output\s+logic\s+\[1599:0\]' },
    @{ Name = 'flat_index_bus'; Pattern = 'MAX_W\s*\*\s*LOGN\s*-\s*1\s*:\s*0.*idx' },
    @{ Name = 'flat_hash_j'; Pattern = '\bhj_msg\b' },
    @{ Name = 'dynamic_bank_scale'; Pattern = '\bbank\s*\*\s*BDEPTH' },
    @{ Name = 'flat_u_dynamic_select'; Pattern = '\bu_in\s*\[[^\]]*\+\s*:' },
    @{ Name = 'flat_v_dynamic_select'; Pattern = '\bv_in\s*\[[^\]]*\+\s*:' },
    @{ Name = 'flat_u_input_port'; Pattern = '\binput\s+logic[^;]*\bu_in\b' },
    @{ Name = 'flat_v_input_port'; Pattern = '\binput\s+logic[^;]*\bv_in\b' },
    @{ Name = 'raw_bank_write_port'; Pattern = '\binput\s+logic[^;]*\bwr_(vec|addr|data|en)\b' }
)
$violations = [System.Collections.Generic.List[string]]::new()
$excludedNames = @(
    'keccak_f1600.sv', 'keccak_f1600_serial.sv', 'sha3_core.sv', 'hqc_xof.sv',
    'hqc_sample2.sv', 'hqc_sample3.sv', 'sampler_fixed_weight.sv',
    'hqc_sparse_mul.sv', 'hqc_pke_keygen.sv', 'hqc_pke_encrypt.sv',
    'hqc_pke_decrypt.sv'
)
Get-ChildItem -LiteralPath $RtlRoot -Recurse -Filter '*.sv' | ForEach-Object {
    $path = $_.FullName
    $relative = $path.Substring($RtlRoot.Length).TrimStart('\')
    if ($relative -like 'legacy\*' -or $_.Name -in $excludedNames) { return }
    $lineNumber = 0
    Get-Content -LiteralPath $path | ForEach-Object {
        $lineNumber++
        $line = ($_ -split '//', 2)[0]
        foreach ($rule in $rules) {
            if ($line -match $rule.Pattern) {
                $violations.Add("$($rule.Name)=$relative`:$lineNumber $($line.Trim())")
            }
        }
    }
}
New-Item -ItemType Directory -Force -Path $ReportRoot | Out-Null
$status = if ($violations.Count) { 'FAIL' } else { 'PASS' }
@("STATUS=$status", "VIOLATION_COUNT=$($violations.Count)") + $violations |
    Set-Content -LiteralPath (Join-Path $ReportRoot 'arch2_structure_gate.txt')
if ($violations.Count) {
    $violations | ForEach-Object { Write-Host $_ }
    throw "Arch2 structural gate failed with $($violations.Count) violation(s)"
}
Write-Host 'Arch2 structural gate: PASS'
