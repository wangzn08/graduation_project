param(
    [Parameter(Mandatory)][string]$RunDirectory,
    [Parameter(Mandatory)][string]$ControlDirectory
)
$ErrorActionPreference='Stop'
$run=(Resolve-Path -LiteralPath $RunDirectory).Path
$control=(Resolve-Path -LiteralPath $ControlDirectory).Path
$traces=@(Get-ChildItem -LiteralPath $run -Filter 'memory_case_*.csv' -File | Sort-Object Name)
if(!$traces.Count){throw 'No memory traces found'}
$totals=foreach($trace in $traces){
    $case=$trace.BaseName.Substring(7)
    $profile="profile_$case.csv"
    if((Get-FileHash -LiteralPath (Join-Path $run $profile)).Hash -ne
       (Get-FileHash -LiteralPath (Join-Path $control $profile)).Hash){
        throw "Cycle profile differs from the control: $case"
    }
    $rows=@(Import-Csv -LiteralPath $trace.FullName)
    $jobs=@($rows | Group-Object job)
    $expected=@(Import-Csv -LiteralPath (Join-Path $run $profile) | Where-Object kind -eq total)
    $log=Get-Content -LiteralPath (Join-Path $run "multikem_$case.log") -Raw
    $shadow=[regex]::Matches($log,'SIM COVERAGE: FINALIZED INDEX SHADOW (\d+)')
    if($jobs.Count -ne 4 -or $expected.Count -ne 4 -or $shadow.Count -ne 4 -or
       $log -notmatch '(?m)^# Errors: 0,' -or $log -match '\*\* Fatal:'){
        throw "Incomplete memory trace regression: $case"
    }
    foreach($job in $jobs){
        $j=[int]$job.Name
        $op=@('keygen','encaps','decaps','reject')[$j]
        $m=[ordered]@{
            Case=$case; Operation=$op; Cycles=0; ScalarReads=0; ScalarWrites=0; AuxReads=0
            MulBusy=0; MulReadCycles=0; BPartial=0; BFull=0; BIdleWhileMulBusy=0
            CompareRequests=0; CompareOwnerBlocked=0; CompareSlotBlocked=0
            CopyCycles=0; CopyReads=0; CopyWrites=0; ReplayBlocksEncoder=0; ReplayEnabledDuringHWrite=0
        }
        foreach($row in $job.Group){
            if([int]$row.cycle -ne ++$m.Cycles){throw "Noncontiguous cycles: $case/$op"}
            $mask=[Convert]::ToInt32($row.mul_bank_mask,16)
            if($mask -ne 0 -and [int]$row.aux_rd){throw "Unexpected B overlap: $case/$op"}
            $m.MulBusy+=[int]$row.mul_busy
            $m.MulReadCycles+=[int]($mask -ne 0)
            $m.BPartial+=[int]($mask -ne 0 -and $mask -ne 255)
            $m.BFull+=[int]($mask -eq 255)
            $m.BIdleWhileMulBusy+=[int]($mask -eq 0 -and [int]$row.mul_busy)
            $m.ScalarReads+=[int]$row.scalar_rd
            $m.ScalarWrites+=[int]$row.scalar_wr
            $m.AuxReads+=[int]$row.aux_rd
            $m.CompareRequests+=[int]$row.compare_req
            $m.CompareOwnerBlocked+=[int]$row.compare_owner_block
            $m.CompareSlotBlocked+=[int]$row.compare_slot_block
            $m.CopyCycles+=[int]$row.copy_state
            $m.CopyReads+=[int]$row.copy_reads
            $m.CopyWrites+=[int]$row.copy_writes
            $m.ReplayBlocksEncoder+=[int]$row.replay_blocks_encoder
            $m.ReplayEnabledDuringHWrite+=[int]$row.h_write_blocks_replay
        }
        if($m.Cycles -ne [int]$expected[$j].cycles -or
           $m.CompareRequests -ne $m.AuxReads+$m.CompareOwnerBlocked+$m.CompareSlotBlocked -or
           $m.CopyReads -ne $m.CopyWrites -or
           $m.CopyWrites -ne [int]$shadow[$j].Groups[1].Value){throw "Trace accounting mismatch: $case/$op"}
        [pscustomobject]$m
    }
}
$totals | Export-Csv -LiteralPath (Join-Path $run 'memory_summary.csv') -NoTypeInformation
$totals | Format-Table Case,Operation,Cycles,CopyCycles,CopyWrites,BPartial,BFull,CompareOwnerBlocked,CompareSlotBlocked,ReplayBlocksEncoder
