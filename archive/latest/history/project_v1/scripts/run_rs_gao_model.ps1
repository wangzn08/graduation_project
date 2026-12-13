# Software feasibility only. Links the existing reference without edits.
param([switch]$Schedule, [switch]$Algebra, [switch]$CertificateSchedule, [switch]$PublicWindow,
      [switch]$Online, [switch]$OnlineSchedule,[switch]$DirectSchedule,[switch]$RootGrid)
$ErrorActionPreference = 'Stop'
if ($OnlineSchedule) { $Online = $true }
if ($DirectSchedule) {$Online=$true}
if ($RootGrid) {$Online=$true}
if ($RootGrid -and ($DirectSchedule -or $OnlineSchedule)) {throw 'Run the root grid screen separately'}
if ($DirectSchedule -and $OnlineSchedule) {throw 'Run direct and retire calendars separately'}
if ($PublicWindow) { $CertificateSchedule = $true }
if ($CertificateSchedule) { $Schedule = $true }
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$c = Join-Path $root 'golden/hqc_c_ref/src'
$out = Join-Path $root 'sim/rs_gao_work'
$reports = Join-Path $root 'reports'
New-Item -ItemType Directory -Force $out,$reports | Out-Null
$exe = Join-Path $out 'check_rs_gao.exe'
if ($Schedule) { $exe = Join-Path $out 'check_rs_gao_schedule.exe' }
if ($Algebra) { $exe = Join-Path $out 'check_rs_gao_algebra.exe' }
if ($CertificateSchedule) { $exe = Join-Path $out 'check_rs_gao_certificate.exe' }
if ($PublicWindow) { $exe = Join-Path $out 'check_rs_gao_public_window.exe' }
if ($Online) { $exe = Join-Path $out 'check_rs_wb_online.exe' }
if ($OnlineSchedule) { $exe = Join-Path $out 'check_rs_wb_retire.exe' }
if ($DirectSchedule) {$exe=Join-Path $out 'check_rs_wb_direct.exe'}
if ($RootGrid) {$exe=Join-Path $out 'check_rs_wb_root_grid.exe'}
if ($Algebra -and $Schedule) { throw 'Run algebra and scheduling experiments separately' }
if ($Online -and ($Algebra -or $Schedule)) { throw 'Run online interpolation separately' }
$arguments = @('-std=c11','-O2','-Wall','-Wextra','-Werror',
    "-I$c/common","-I$c/common/hqc-1","-I$c/ref","-I$c/ref/hqc-1",
    "$root/sim/check_rs_gao.c","$c/ref/reed_solomon.c","$c/ref/gf.c",
    "$c/common/fft.c","$c/common/crypto_memset.c",'-o',$exe)
if ($Schedule) { $arguments += '-DHQC_GAO_SCHEDULE' }
if ($Algebra) { $arguments += '-DHQC_GAO_ALGEBRA' }
if ($CertificateSchedule) { $arguments += '-DHQC_GAO_CERTIFICATE_SCHEDULE' }
if ($PublicWindow) { $arguments += '-DHQC_GAO_PUBLIC_WINDOW' }
if ($Online) { $arguments += '-DHQC_WB_ONLINE' }
if ($Online) { $arguments += "$c/ref/reed_muller.c" }
if ($OnlineSchedule) { $arguments += '-DHQC_WB_RETIRE_SCHEDULE' }
if ($DirectSchedule) {$arguments+='-DHQC_WB_DIRECT_SCHEDULE'}
if ($RootGrid) {$arguments+='-DHQC_WB_ROOT_GRID'}
& C:/msys64/mingw64/bin/gcc.exe @arguments
if ($LASTEXITCODE) { throw 'Gao model compilation failed' }
$result = & $exe
if ($LASTEXITCODE) { throw 'Gao model/reference differential failed' }
$reportName = if ($Schedule) { 'rs_gao_schedule.txt' } else { 'rs_gao_model.txt' }
if ($Algebra) { $reportName = 'rs_gao_algebra.txt' }
if ($CertificateSchedule) { $reportName = 'rs_gao_certificate_schedule.txt' }
if ($PublicWindow) { $reportName = 'rs_gao_public_window.txt' }
if ($Online) { $reportName = 'rs_wb_online.txt' }
if ($OnlineSchedule) { $reportName = 'rs_wb_retire_schedule.txt' }
if ($DirectSchedule) {$reportName='rs_wb_direct_schedule.txt'}
if ($RootGrid) {$reportName='rs_wb_root_grid.txt'}
$result | Tee-Object -FilePath (Join-Path $reports $reportName)
if (($result -join [Environment]::NewLine) -notmatch 'GAO MODEL: 4900 cases PASSED') {
    throw 'Gao model did not finish all tests'
}
if ($Schedule -and ([regex]::Matches(($result -join [Environment]::NewLine),
    'SCHEDULE mode=.*ALL 4900 PASSED')).Count -ne 24) {
    throw 'Gao schedule matrix did not complete'
}
if ($Schedule -and ($result -join [Environment]::NewLine) -notmatch
    'SCHEDULE PORT CHECKER: 5/5 negative cases PASSED') {
    throw 'Gao port-checker negative tests did not complete'
}
if ($Algebra -and ([regex]::Matches(($result -join [Environment]::NewLine),
    'ALGEBRA SCREEN variant=.*trials=4900 accepted=\d+ mismatches=0')).Count -ne 2) {
    throw 'Algebra experiment did not complete both equivalence screens'
}
if ($Online -and ($result -join [Environment]::NewLine) -notmatch
    'ONLINE WB: 4900/4900 bounded-decision comparisons PASSED') {
    throw 'Online interpolation did not finish the differential screen'
}
if ($Online -and ($result -join [Environment]::NewLine) -notmatch
    'REENCODED WB: 4900/4900 bounded-decision comparisons PASSED') {
    throw 'Re-encoded online interpolation did not finish the differential screen'
}
if ($RootGrid -and ($result -join [Environment]::NewLine) -notmatch
    'ROOT GRID: 4900 bounded-decision comparisons PASSED') {
    throw 'Root-grid comparison did not finish'
}
if ($RootGrid -and ($result -join [Environment]::NewLine) -notmatch
    'ROOT GRID SCHEDULE: 4900 comparisons PASSED cycles=226 products=834 inverses=16') {
    throw 'Root-grid fixed-issue schedule did not finish'
}
if ($OnlineSchedule -and ($result -join [Environment]::NewLine) -notmatch
    'WB RETIRE: 4900/4900 bounded-decision comparisons PASSED') {
    throw 'Online retire calendar did not finish differential checks'
}
if ($OnlineSchedule -and ($result -join [Environment]::NewLine) -notmatch
    'WB RETIRE PORT CHECKER: 7/7 negative cases and writeback bypass PASSED') {
    throw 'Online retire negative checker tests did not finish'
}
if ($DirectSchedule -and (($result -join [Environment]::NewLine) -notmatch 'DIRECT SCHEDULE: 4900 bounded comparisons PASSED' -or
    ($result -join [Environment]::NewLine) -notmatch 'DIRECT PORT CHECKER: 12/12 negative cases and positive F bypass PASSED')) {
    throw 'Direct-form calendar or checker tests did not complete'
}
