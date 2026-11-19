# Reoptimize the exact routed netlist; the clock and path constraints are retained.
set out [file normalize [lindex $argv 0]]
set source [file normalize [lindex $argv 1]]
open_checkpoint [file join $source post_route.dcp]
phys_opt_design -directive AggressiveExplore
report_utilization -file [file join $out utilization_route.rpt]
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
report_ram_utilization -file [file join $out ram_route.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
check_timing -verbose -file [file join $out check_timing.rpt]
report_route_status -file [file join $out route_status.rpt]
report_drc -checks {MDRV-1 LUTLP-1} -file [file join $out drc_route.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set f [open [file join $source route_metrics.txt] r]
set previous [read $f]
close $f
set metrics [open [file join $out route_metrics.txt] w]
foreach key {VARIANT PART DEFINES} {
    if {![regexp -line "^${key}=(.*)$" $previous -> value]} {error "Missing source metric $key"}
    puts $metrics "$key=$value"
}
puts $metrics "SOURCE=post-route AggressiveExplore"
puts $metrics "PERIOD_NS=[format %.3f [get_property PERIOD [get_clocks clk]]]"
foreach {key delay} {WNS max WHS min} {
    puts $metrics "$key=[get_property SLACK [get_timing_paths -quiet -delay_type $delay -max_paths 1]]"
}
puts $metrics "DSP=[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48*}]]"
puts $metrics "LATCH=[llength [get_cells -quiet -hier -filter {REF_NAME =~ LD*}]]"
close $metrics
