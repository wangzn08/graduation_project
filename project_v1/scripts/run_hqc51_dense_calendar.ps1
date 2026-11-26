param([ValidateSet(32,64,128,256)][int]$Width=128,
      [ValidateSet(1,2,3,4,8)][int]$TileWords=4,
      [ValidateRange(1,100)][int]$RandomCases=12, [switch]$FuseTileInput, [switch]$FirstTouch)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$reports=Join-Path $root 'reports/thesis_v51'
$ref=Join-Path $reports 'upstream'
$pin='06567ccbad10580d78dd7863b15d23f41076d57f'
$receipt=Get-Content (Join-Path $reports 'kat_ref/reference_gate.txt') -Raw
if ($receipt -notmatch "(?m)^UPSTREAM_REVISION=$pin\r?$" -or $receipt -notmatch '(?m)^STATUS=PASS\r?$') {
    throw 'Pinned HQC v5.1 reference receipt is missing or failed'
}
$revision=& git -C $ref rev-parse HEAD
if ($LASTEXITCODE -or $revision -cne $pin) { throw 'Unexpected C reference revision' }
$dirty=& git -C $ref status --porcelain --untracked-files=no -- src/ref src/common
if ($LASTEXITCODE -or $dirty) { throw 'C reference source worktree is dirty' }
$tag="w${Width}_tile${TileWords}_fuse$([int][bool]$FuseTileInput)_first$([int][bool]$FirstTouch)"
$out=Join-Path $reports "dense_calendar/$tag"
New-Item -ItemType Directory -Force $out | Out-Null
$vectors=Join-Path $out 'products.txt'
$argsForModel=@('--width',"$Width",'--resident-words',"$TileWords",'--random',"$RandomCases",'--vectors-out',$vectors)
if ($FuseTileInput) { $argsForModel+='--fuse-tile-input' }
if ($FirstTouch) { $argsForModel+='--first-touch' }
$result=& python (Join-Path $PSScriptRoot 'model_hqc51_dense_calendar.py') @argsForModel
if ($LASTEXITCODE) { throw 'Dense calendar model failed' }
$exe=Join-Path $out 'check_dense_calendar.exe'
& gcc -O2 -Wall -Wextra "-I$ref/src/ref" "-I$ref/src/ref/hqc-1" "-I$ref/src/common/hqc-1" `
    (Join-Path $root 'sim/check_hqc51_dense_calendar.c') (Join-Path $ref 'src/ref/gf2x.c') -o $exe
if ($LASTEXITCODE) { throw 'Dense calendar C harness compile failed' }
$cResult=& $exe $vectors
$expect=2*($RandomCases+1)
if ($LASTEXITCODE -or $cResult -cne "HQC51 DENSE CALENDAR C PASS: $expect cases") {
    throw 'Dense calendar C comparison failed'
}
$json=$result | ConvertFrom-Json
$json | Add-Member -NotePropertyMembers @{
    CReferenceRevision=$revision; CReferenceProducts=$expect
    ProductsSha256=(Get-FileHash $vectors).Hash
}
$json | ConvertTo-Json -Depth 6 | Set-Content (Join-Path $out 'report.json')
$cResult
