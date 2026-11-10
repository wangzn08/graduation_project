set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports l8_sdp_operand]
set fast_stage 0
if {[info exists ::env(HQC_SDP_FAST_STAGE)] && $::env(HQC_SDP_FAST_STAGE) eq "1"} {
    set fast_stage 1
    append out _faststage
}
set defines {HQC_VIVADO HQC_SHARED_FUNNEL}
if {[info exists ::env(HQC_NARROW_FUNNEL)] && $::env(HQC_NARROW_FUNNEL) eq "1"} {
    append out _narrow
    lappend defines HQC_NARROW_FUNNEL
}
if {[info exists ::env(HQC_SDP_FUNNEL_AUDIT)] && $::env(HQC_SDP_FUNNEL_AUDIT) eq "1"} {
    append out _audit
}
file mkdir $out
cd $out
set_property verilog_define $defines [current_fileset]
foreach path {mem/hqc_bram_sdpram.sv mem/hqc_vec128_sdp_phase.sv
              mem/hqc_l8_sdp_operand.sv core/hqc_sparse_mul_b128_l8.sv} {
    read_verilog -sv [file join $root src rtl $path]
}
read_verilog -sv [file join $root sim hqc_l8_sdp_timing_top.sv]
synth_design -top hqc_l8_sdp_timing_top -part xc7a200tfbg484-3 \
    -generic FAST_STAGE=$fast_stage -mode out_of_context -flatten_hierarchy rebuilt \
    -max_dsp 0 -directive AreaOptimized_high
# Contract: fast rising edges occur 2 and 6 ns after the core edge.
# Clocks are timed against each other; no asynchronous or false paths.
create_clock -name core -period 8 [get_ports clk]
create_clock -name fast -period 4 -waveform {2 4} [get_ports clk_fast]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y1 [get_ports clk_fast]
opt_design
place_design -directive Explore
phys_opt_design -directive Explore
route_design -directive Explore
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
report_clock_interaction -file [file join $out clocks.rpt]
foreach {from to} {core fast fast core} {
    report_timing -from [get_clocks $from] -to [get_clocks $to] -delay_type min_max \
        -max_paths 5 -file [file join $out ${from}_to_${to}.rpt]
}
report_route_status -file [file join $out route_status.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set wns [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]
set whs [get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]
if {$wns < 0 || $whs < 0} {
    error "L8/SDP related-clock timing failed: WNS=$wns WHS=$whs; reports retained"
}
