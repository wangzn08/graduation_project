# OOC kernel timing only; no board I/O timing or complete RS signoff.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports wb_basis]
open_checkpoint [file join $out post_synth.dcp]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
opt_design
place_design -directive Explore
phys_opt_design -directive Explore
route_design -directive Explore
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
report_route_status -file [file join $out route_status.rpt]
report_drc -checks {MDRV-1 LUTLP-1} -file [file join $out drc_route.rpt]
set setup [get_property SLACK [get_timing_paths -quiet -delay_type max -max_paths 1]]
set hold [get_property SLACK [get_timing_paths -quiet -delay_type min -max_paths 1]]
if {$setup eq "" || $hold eq ""} { error "Missing kernel timing paths" }
if {$setup<0 || $hold<0} { error "WB kernel misses 8 ns setup/hold" }
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {
    error "WB kernel DSP/latch gate failed"
}
if {[llength [get_drc_violations -quiet]]} { error "WB kernel DRC gate failed" }
write_checkpoint -force [file join $out post_route.dcp]
