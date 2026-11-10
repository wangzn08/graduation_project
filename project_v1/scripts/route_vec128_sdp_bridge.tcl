set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports sdp_bridge]
set generated [expr {[info exists ::env(HQC_SDP_CLOCKED)] && $::env(HQC_SDP_CLOCKED) eq "1"}]
if {$generated} { append out _clocked }
file mkdir $out
cd $out
set_property verilog_define HQC_VIVADO [current_fileset]
foreach module {hqc_bram_sdpram hqc_vec128_sdp_phase hqc_vec128_sdp_bridge} {
    read_verilog -sv [file join $root src rtl mem $module.sv]
}
set top hqc_vec128_sdp_bridge
if {$generated} {
    set top hqc_vec128_sdp_clocked
    read_verilog -sv [file join $root src rtl mem hqc_sdp_clock.sv]
    read_verilog -sv [file join $root sim $top.sv]
}
synth_design -top $top -part xc7a200tfbg484-3 \
    -mode out_of_context -max_dsp 0 -directive AreaOptimized_high
# The two ports represent related clocks from a common reference.
create_clock -name core -period 8 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
if {!$generated} {
    create_clock -name fast -period 4 -waveform {2 4} [get_ports clk_fast]
    set_property HD.CLK_SRC BUFGCTRL_X0Y1 [get_ports clk_fast]
}
opt_design
place_design -directive Explore
phys_opt_design -directive Explore
route_design -directive Explore
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
report_clock_interaction -file [file join $out clocks.rpt]
report_clocks -file [file join $out waveforms.rpt]
report_route_status -file [file join $out route_status.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set wns [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]
set whs [get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]
set r36 [llength [get_cells -hierarchical -quiet -filter {REF_NAME == RAMB36E1}]]
set r18 [llength [get_cells -hierarchical -quiet -filter {REF_NAME == RAMB18E1}]]
set dsp [llength [get_cells -hierarchical -quiet -filter {REF_NAME =~ DSP48*}]]
puts "SDP bridge: WNS=$wns WHS=$whs RAMB36=$r36 RAMB18=$r18 DSP=$dsp"
if {$wns < 0 || $whs < 0 || $r36 != 16 || $r18 != 0 || $dsp != 0} {
    error "SDP bridge timing or mapping gate failed; reports retained"
}
