# Paired physical comparison; no I/O timing or board-level closure is claimed.
set root [file normalize [file join [file dirname [info script]] ..]]
set labels {fast32 term1}
if {[info exists ::env(HQC_RM_ROUTE_LABELS)]} { set labels $::env(HQC_RM_ROUTE_LABELS) }
foreach label $labels {
    open_checkpoint [file join $root reports rm_decision $label post_synth.dcp]
    set out [file join $root reports rm_decision ${label}_150mhz]
    file mkdir $out
    cd $out
    create_clock -name clk -period 6.667 [get_ports clk]
    set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
    opt_design
    place_design -directive Explore
    phys_opt_design -directive Explore
    route_design -directive Explore
    report_utilization -hierarchical -file hierarchy_route.rpt
    report_timing_summary -delay_type min_max -file timing_route.rpt
    report_route_status -file route_status.rpt
    report_drc -checks {MDRV-1 LUTLP-1} -file drc.rpt
    write_checkpoint -force post_route.dcp
    close_design
}
