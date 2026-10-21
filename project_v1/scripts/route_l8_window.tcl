set root [file normalize [file join [file dirname [info script]] ..]]
set variant $::env(HQC_ROUTE_VARIANT)
if {$variant ni {window window_range_fo window_range_fo_shared window_range_fo_fresh_control window_range_fo_shared_rsconst window_range_fo_shared_fresh_rs_control window_range_fo_shared_rsconst_vector window_range_fo_shared_rsconst_fresh_vector_control window_range_fo_shared_rsconst_vector_overlap window_range_fo_shared_rsconst_vector_fresh_overlap_control window_range_fo_shared_rsconst_vector_bitmap window_range_fo_shared_rsconst_vector_fresh_bitmap_control}} { error "Unsupported route variant" }
set reports [file join $root reports l8_window kem_$variant]
open_checkpoint [file join $reports post_synth.dcp]
set period 6.667
if {[info exists ::env(HQC_ROUTE_PERIOD)]} { set period $::env(HQC_ROUTE_PERIOD) }
create_clock -name clk -period $period [get_ports clk]
if {[info exists ::env(HQC_ROUTE_TAG)] && $::env(HQC_ROUTE_TAG) ne ""} {
    set reports [file join $reports route_$::env(HQC_ROUTE_TAG)]
    file mkdir $reports
}
# OOC reference clock root, not a board pin assignment or chip clock-tree signoff.
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
opt_design
place_design -directive Explore
phys_opt_design -directive Explore
route_design -directive Explore
report_utilization -file [file join $reports utilization_route.rpt]
report_utilization -hierarchical -file [file join $reports hierarchy_route.rpt]
report_timing_summary -delay_type min_max -max_paths 20 -file [file join $reports timing_route.rpt]
report_route_status -file [file join $reports route_status.rpt]
report_drc -file [file join $reports drc_route.rpt]
write_checkpoint -force [file join $reports post_route.dcp]
set fp [open [file join $reports implementation_scope.txt] w]
puts $fp "OOC_INTERNAL_PLACEMENT_AND_ROUTING_ONLY"
puts $fp "CLOCK_PERIOD_NS=$period\nREFERENCE_CLOCK_ROOT=BUFGCTRL_X0Y0"
puts $fp "NO_BOARD_LOC_IOSTANDARD_OR_IO_DELAYS\nNO_BITSTREAM"
close $fp
set path [get_timing_paths -quiet -delay_type max -max_paths 1]
if {[llength $path] != 1} { error "No routed setup timing path" }
set wns [get_property SLACK $path]
set hold_path [get_timing_paths -quiet -delay_type min -max_paths 1]
if {[llength $hold_path] != 1} { error "No routed hold timing path" }
set whs [get_property SLACK $hold_path]
set dsp_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]]
set gate [expr {$wns >= 0.0 && $whs >= 0.0 && $dsp_count == 0 ? "PASS" : "FAIL"}]
set fp [open [file join $reports route_gate.txt] w]
puts $fp "VARIANT=$variant\nPERIOD_NS=$period\nWNS_NS=$wns\nWHS_NS=$whs\nDSP_COUNT=$dsp_count\nTIMING_GATE=$gate"
puts $fp "SCOPE=OOC_REFERENCE_CLOCK_NOT_BOARD_SIGNOFF"
close $fp
puts "ROUTED_TIMING_GATE=$gate WNS=$wns"
