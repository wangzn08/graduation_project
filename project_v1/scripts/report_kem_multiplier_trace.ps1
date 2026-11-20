param(
    [Parameter(Mandatory)][string]$RunDirectory,
    [Parameter(Mandatory)][string]$ControlDirectory
)
$ErrorActionPreference='Stop'
$run=(Resolve-Path -LiteralPath $RunDirectory).Path
$control=(Resolve-Path -LiteralPath $ControlDirectory).Path
$traces=@(Get-ChildItem -LiteralPath $run -Filter 'multiply_case_*.csv' -File | Sort-Object Name)
if($traces.Count -ne 10){throw 'Expected ten multiplier traces'}
$stats=foreach($trace in $traces){
    $case=$trace.BaseName.Substring(9)
    $profile="profile_$case.csv"
    if((Get-FileHash -LiteralPath (Join-Path $run $profile)).Hash -ne
        (Get-FileHash -LiteralPath (Join-Path $control $profile)).Hash){
        throw "Cycle profile differs: $case"
    }
    $groups=@(Import-Csv -LiteralPath $trace.FullName | Group-Object job,operation)
    if($groups.Count -ne 9){throw "Expected nine multiplier invocations: $case"}
    foreach($group in $groups){
        $m=[ordered]@{Case=$case;Job=$group.Group[0].job;Operation=$group.Group[0].operation
            Cycles=0;ReadCycles=0;Reads=0;Aligned=0;Updates=0;Rmw=0;UniqueWords=0
            MaxSpan=0;Retired=0;RawOutputValid=0;EarlyTail=0;EarlyIssue=0;IdleTail=0}
        $previous=[int]$group.Group[0].cycle-1
        foreach($row in $group.Group){
            if([int]$row.cycle -ne ++$previous){throw "Noncontiguous multiplier cycles: $case/$($group.Name)"}
            $m.Cycles++
            $mask=[Convert]::ToInt32($row.read_mask,16)
            if($mask){$m.ReadCycles++}
            for($bit=0;$bit -lt 8;$bit++){$m.Reads+=($mask -shr $bit) -band 1}
            $m.Aligned+=[int]$row.aligned
            $m.Updates+=[int]$row.updates
            $m.Rmw+=[int]$row.rmw
            $m.UniqueWords+=[int]$row.unique_words
            $m.MaxSpan=[Math]::Max([int]$m.MaxSpan,[int]$row.word_span)
            $m.Retired+=[int]$row.retire
            $m.RawOutputValid+=[int]$row.output
            $m.EarlyTail+=[int]$row.early_tail
            $m.EarlyIssue+=[int]$row.group_issue
            if([int]$row.early_tail -and !$mask -and ![int]$row.updates -and ![int]$row.retire){$m.IdleTail++}
        }
        if($m.Updates -lt $m.Rmw -or $m.Updates -lt $m.UniqueWords -or
            $m.Retired % 139 -ne 0){
            throw "Inconsistent window accounting: $case/$($group.Name)"
        }
        [pscustomobject]$m
    }
}
$stats | Export-Csv -LiteralPath (Join-Path $run 'multiply_summary.csv') -NoTypeInformation
$stats | Where-Object Case -eq case_00 | Format-Table
