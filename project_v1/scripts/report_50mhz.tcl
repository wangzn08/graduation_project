set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports]
open_checkpoint [file join $root project_v1.runs impl_1 hqc_kem_top_routed.dcp]
reset_timing
create_clock -name clk -period 20.000 [get_ports clk]
update_timing
report_timing_summary -delay_type max -max_paths 20 -report_unconstrained \
    -file [file join $reports post_route_50mhz_timing.rpt]
set worst [get_timing_paths -quiet -delay_type max -max_paths 1]
set failing [get_timing_paths -quiet -delay_type max -slack_lesser_than 0.0 -max_paths 100000]
set fp [open [file join $reports timing_50mhz.txt] w]
if {[llength $worst] > 0} {
    puts $fp "WNS=[get_property SLACK [lindex $worst 0]]"
} else {
    puts $fp "WNS=NO_CONSTRAINED_PATH"
}
puts $fp "FAILING_SETUP_PATHS=[llength $failing]"
close $fp
close_design
