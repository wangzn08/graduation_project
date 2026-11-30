set root [file normalize [file join [file dirname [info script]] ..]]
if {$argc > 1 || ($argc == 1 && [lindex $argv 0] ne "split350")} {
    error "Use split350 or the default phase harness"
}
set split [expr {$argc == 1}]
set period [expr {$split ? 1000.0/350.0 : 4.0}]
set out [file join $root reports [expr {$split ? "sdp_phase_aux_split_bram" : "sdp_phase_aux"}]]
file mkdir $out
set defines {HQC_VIVADO}
if {$split} { lappend defines HQC_VECTOR_SPLIT_BRAM }
set_property verilog_define $defines [current_fileset]
read_verilog -sv [list \
    [file join $root src rtl mem hqc_bram_sdpram.sv] \
    [file join $root src rtl mem hqc_vec128_sdp_phase.sv]]
synth_design -top hqc_vec128_sdp_phase -part xc7a200tfbg484-3 \
    -mode out_of_context -max_dsp 0 -flatten_hierarchy rebuilt
create_clock -name clk_fast -period $period [get_ports clk_fast]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk_fast]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
opt_design
place_design -directive Explore
phys_opt_design -directive Explore
route_design -directive Explore
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
report_route_status -file [file join $out route_status.rpt]
report_drc -file [file join $out drc_route.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set r36 [llength [get_cells -hier -quiet -filter {REF_NAME == RAMB36E1}]]
set r18 [llength [get_cells -hier -quiet -filter {REF_NAME == RAMB18E1}]]
set dsp [llength [get_cells -hier -quiet -filter {REF_NAME =~ DSP48*}]]
set wns [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]
set whs [get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]
set f [open [file join $out gate.txt] w]
puts $f "PERIOD_NS=$period\nRAMB36=$r36\nRAMB18=$r18\nDSP=$dsp\nWNS_NS=$wns\nWHS_NS=$whs"
close $f
if {$r36 != ($split ? 8 : 16) || $r18 != ($split ? 8 : 0) || $dsp != 0 || $wns < 0 || $whs < 0} {
    error "SDP phase prototype mapping or timing gate failed; reports retained"
}
