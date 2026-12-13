# 复核已经布线的同一网表，输入为 DCP 路径及待查周期（ns）。
if {[llength $argv] < 2} {error "usage: time_checkpoint.tcl routed.dcp period_ns ..."}
set dcp [file normalize [lindex $argv 0]]
open_checkpoint $dcp
foreach period [lrange $argv 1 end] {
    if {![string is double -strict $period] || $period <= 0} {error "invalid period: $period"}
    create_clock -name clk -period $period [get_ports clk]
    set name [format {routed_%05dps_timing.rpt} [expr {round($period*1000)}]]
    report_timing_summary -report_unconstrained -file [file join [file dirname $dcp] $name]
}
