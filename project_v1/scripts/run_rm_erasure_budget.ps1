param([ValidateRange(1,100000)][int]$Cases = 1000)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$gold = Join-Path $root 'golden/hqc_c_ref'
$build = Join-Path $root 'sim/rm_erasure_work'
$reports = Join-Path $root 'reports/rm_erasure'
New-Item -ItemType Directory -Force $build,$reports | Out-Null
$exe = Join-Path $build 'check_rm_erasure_budget.exe'
$arguments = @('-std=c11','-O2','-Wall','-Wextra','-Werror')
foreach ($inc in @('src/common','src/common/hqc-1','src/ref','src/ref/hqc-1','lib/fips202')) {
    $arguments += "-I$gold/$inc"
}
$arguments += "$root/sim/check_rm_erasure_budget.c"
$arguments += @(Get-ChildItem "$gold/src/common" -Filter *.c -File | ForEach-Object FullName)
$arguments += @(Get-ChildItem "$gold/src/ref" -Filter *.c -File | ForEach-Object FullName)
$arguments += @("$gold/lib/fips202/fips202.c",'-o',$exe)
& C:/msys64/mingw64/bin/gcc.exe @arguments
if ($LASTEXITCODE) { throw 'RM erasure screen compilation failed' }
$result = & $exe $Cases "$reports/budget_$Cases.csv" "$reports/joint_$Cases.csv"
if ($LASTEXITCODE) { throw 'RM certificate/reference check failed' }
$result | Tee-Object -FilePath "$reports/summary_$Cases.txt"
if (($result -join [Environment]::NewLine) -notmatch 'CERTIFIED LABEL CHECK: PASSED') {
    throw 'RM erasure screen incomplete'
}
if (($result -join [Environment]::NewLine) -notmatch
    'ERROR ERASURE ORACLE: 1024 guaranteed-radius cases PASSED') {
    throw 'Error-erasure oracle self-test incomplete'
}
$rows = @(Import-Csv "$reports/budget_$Cases.csv")
if ($rows.Count -ne 40) { throw 'Budget matrix incomplete' }
foreach ($row in $rows) {
    if ([long]$row.frames -ne $Cases -or [long]$row.symbols -ne 46*$Cases -or
        [long]$row.certified + [long]$row.erasures -ne 46*$Cases) {
        throw 'Budget accounting mismatch'
    }
}
$groups = @(Import-Csv "$reports/joint_$Cases.csv" | Group-Object dataset,prefix,budget)
if ($groups.Count -ne 40) { throw 'Joint error/erasure matrix incomplete' }
foreach ($group in $groups) {
    if (($group.Group | Measure-Object -Property frames -Sum).Sum -ne $Cases) {
        throw 'Joint histogram accounting mismatch'
    }
}
