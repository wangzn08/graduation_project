set root [file normalize [file join [file dirname [info script]] ..]]
set reports [file join $root reports l8_window kem_window]
open_checkpoint [file join $reports post_synth.dcp]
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
puts $fp "CLOCK_PERIOD_NS=6.667\nREFERENCE_CLOCK_ROOT=BUFGCTRL_X0Y0"
puts $fp "NO_BOARD_LOC_IOSTANDARD_OR_IO_DELAYS\nNO_BITSTREAM"
close $fp
