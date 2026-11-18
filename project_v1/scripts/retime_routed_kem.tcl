# Re-analyze an already routed netlist at slower input clocks; no reroute,
# no MMCM ratio changes, and no path exceptions. Clock-tree topology is fixed.
set root [file normalize [file join [file dirname [info script]] ..]]
if {[llength $argv] < 1 || [llength $argv] > 2} { error "Usage: retime_routed_kem.tcl experiment_tag ?postopt?" }
set tag [lindex $argv 0]
if {![regexp {^[a-z0-9_]+$} $tag]} { error "Invalid experiment tag" }
set matches [glob -nocomplain -directory [file join $root reports l8_window] kem_*_$tag]
if {[llength $matches] != 1} { error "Need exactly one experiment checkpoint" }
set source_dir [file join [lindex $matches 0] route_area22]
set output_name route_retimed
if {[llength $argv] == 2} {
    if {[lindex $argv 1] ne "postopt"} { error "Only the postopt sub-variant is supported" }
    set source_dir [file join $source_dir postopt]
    set output_name route_retimed_postopt
}
open_checkpoint [file join $source_dir post_route.dcp]
set report_dir [file join [lindex $matches 0] $output_name]
file mkdir $report_dir
file delete -force [file join $report_dir route_gate.txt]
set fp [open [file join $report_dir sweep.tsv] w]
puts $fp "period_ns\twns_ns\twhs_ns\tgate"
set chosen ""
foreach period {8.000 8.250 8.500 8.750 9.000 9.250 9.500 9.750 10.000 10.500 11.000 11.500 12.000 12.500} {
    # 8x VCO remains within the 7-series 600..1200 MHz range over this sweep.
    create_clock -name clk -period $period [get_ports clk]
    set setup [get_timing_paths -quiet -delay_type max -max_paths 1]
    set hold [get_timing_paths -quiet -delay_type min -max_paths 1]
    if {[llength $setup] != 1 || [llength $hold] != 1} { error "Missing timing paths" }
    set wns [get_property SLACK $setup]
    set whs [get_property SLACK $hold]
    set ok [expr {$wns >= 0 && $whs >= 0}]
    puts $fp "$period\t$wns\t$whs\t[expr {$ok ? {PASS} : {FAIL}}]"
    flush $fp
    if {$ok && $chosen eq ""} { set chosen $period }
}
close $fp
if {$chosen eq ""} {
    report_timing_summary -delay_type min_max -max_paths 5 -file [file join $report_dir timing_last_fail.rpt]
    error "No setup/hold-clean frequency in bounded legal-VCO sweep"
}
create_clock -name clk -period $chosen [get_ports clk]
report_timing_summary -delay_type min_max -max_paths 10 -file [file join $report_dir timing_route.rpt]
report_clocks -file [file join $report_dir clocks.rpt]
report_clock_interaction -file [file join $report_dir clock_interaction.rpt]
check_timing -verbose -file [file join $report_dir check_timing.rpt]
set fp [open [file join $report_dir check_timing.rpt] r]
set check_text [read $fp]
close $fp
foreach category {no_clock constant_clock unconstrained_internal_endpoints multiple_clock generated_clocks loops latch_loops} {
    if {![regexp [format {checking %s \(([0-9]+)\)} $category] $check_text -> count] || $count != 0} {
        error "Internal timing coverage gate failed: $category"
    }
}
report_utilization -file [file join $report_dir utilization_route.rpt]
report_drc -file [file join $report_dir drc_route.rpt]
foreach violation [get_drc_violations -quiet] {
    if {[get_property SEVERITY $violation] in {{Critical Warning} Error}} {
        error "Internal DRC gate failed: $violation"
    }
}
set dsps [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]]
set latches [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ LD*}]]
if {$dsps || $latches} { error "DSP/latch gate failed" }
set fp [open [file join $report_dir route_gate.txt] w]
puts $fp "PERIOD_NS=$chosen\nWNS_NS=[get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]"
puts $fp "WHS_NS=[get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]"
puts $fp "DSP_COUNT=$dsps\nLATCH_COUNT=$latches\nTIMING_GATE=PASS"
puts $fp "INTERNAL_TIMING_COVERAGE=PASS\nDRC_ERROR_CRITICAL_WARNING=0"
puts $fp "SCOPE=OOC_ROUTED_NETLIST_REANALYZED_AT_SLOWER_CLOCK_NO_REROUTE_NO_BOARD_IO"
close $fp
write_checkpoint -force [file join $report_dir post_route.dcp]
puts "ROUTED_RETIMING_PASS PERIOD_NS=$chosen"
