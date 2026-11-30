param([Parameter(Mandatory)][string]$LogPath,
      [switch]$OverlapScreen,
      [ValidateRange(1, [int]::MaxValue)][int]$TargetCycles = 8000)
$ErrorActionPreference = 'Stop'
$text = Get-Content -Raw -LiteralPath $LogPath
$pass = [regex]::Match($text, 'HQC51 DECAPS PASS: cases=(\d+) valid=(\d+)\.\.(\d+) reject=(\d+)\.\.(\d+) cycles')
if (!$pass.Success -or $text -notmatch '(?m)^# Errors: 0,' -or
    $text -match '(?m)^#\s+\*\*\s+(Fatal|Error):') { throw 'No clean Decaps PASS in profile' }

$required = @('ST_V51_COPY_S','DC_CODEC_START','codec_message','DC_G_START',
              'EC_RNG_PREFILL','EC_R2_COPY','EC_U_XOR_READ','EC_S_PREP',
              'EC_V_XOR_READ','ST_DONE')
$samples = [ordered]@{}
$pattern = '(?m)^# DECAPS (?:PROFILE|EVENT) (.+?case_(\d+)(_reject)?_) cycle=(\d+) (\w+)'
foreach ($record in [regex]::Matches($text, $pattern)) {
    $id = $record.Groups[2].Value
    $kind = if ($record.Groups[3].Success) { 'reject' } else { 'valid' }
    $key = "${id}_$kind"
    if (!$samples.Contains($key)) { $samples[$key] = @{ id = $id; kind = $kind; marks = @{} } }
    $name = $record.Groups[5].Value
    if ($samples[$key].marks.ContainsKey($name)) { throw "Repeated marker $name in $key" }
    $samples[$key].marks[$name] = [int]$record.Groups[4].Value
}
if ($samples.Count -ne 2 * [int]$pass.Groups[1].Value) { throw 'Missing profiled cases' }
$rows = foreach ($sample in $samples.Values) {
    $m = $sample.marks
    $prior = 0
    foreach ($name in $required) {
        if (!$m.ContainsKey($name) -or $m[$name] -lt $prior) {
            throw "Missing or out-of-order marker $name in $($sample.id)/$($sample.kind)"
        }
        $prior = $m[$name]
    }
    [pscustomobject]@{
        case = $sample.id; kind = $sample.kind
        entry_to_key_copy = $m.ST_V51_COPY_S
        key_copy_to_codec_start = $m.DC_CODEC_START - $m.ST_V51_COPY_S
        codec_start_to_message = $m.codec_message - $m.DC_CODEC_START
        message_to_support_prefill = $m.EC_RNG_PREFILL - $m.codec_message
        support_prefill_to_r2_copy = $m.EC_R2_COPY - $m.EC_RNG_PREFILL
        r2_copy_to_u_compare = $m.EC_U_XOR_READ - $m.EC_R2_COPY
        u_compare_to_s_prepare = $m.EC_S_PREP - $m.EC_U_XOR_READ
        s_prepare_to_v_compare = $m.EC_V_XOR_READ - $m.EC_S_PREP
        v_compare_to_done_marker = $m.ST_DONE - $m.EC_V_XOR_READ
        done_marker = $m.ST_DONE
    }
}
foreach ($group in $rows | Group-Object case) {
    if ($group.Count -ne 2) { throw "Missing valid/reject pair for case $($group.Name)" }
}
foreach ($kind in 'valid','reject') {
    # The FSM phase logger observes ST_DONE one edge after the TB cycle count.
    $reported = @($rows | Where-Object kind -eq $kind | ForEach-Object { $_.done_marker - 1 })
    $stats = $reported | Measure-Object -Minimum -Maximum
    $offset = if ($kind -eq 'valid') { 2 } else { 4 }
    if ($stats.Minimum -ne [int]$pass.Groups[$offset].Value -or
        $stats.Maximum -ne [int]$pass.Groups[$offset+1].Value) {
        throw "Profile cycle boundary disagrees with the $kind simulation receipt"
    }
}
if ($OverlapScreen) {
    $rows = foreach ($row in $rows) {
        $measured = $row.done_marker - 1
        # Deliberately optimistic: remove entire phases, including their
        # control and join overhead. This is not a realizable schedule.
        $codec = $row.codec_start_to_message
        $compare = $row.u_compare_to_s_prepare + $row.v_compare_to_done_marker
        $optimistic = $measured - $codec - $compare
        [pscustomobject]@{
            case = $row.case; kind = $row.kind
            measured = $measured; target = $TargetCycles
            required_savings = [Math]::Max(0, $measured - $TargetCycles)
            codec_interval = $codec; compare_intervals = $compare
            optimistic_no_codec_or_compare_intervals = $optimistic
            residual_gap = [Math]::Max(0, $optimistic - $TargetCycles)
        }
    }
}
ConvertTo-Json -InputObject @($rows) -Depth 3
