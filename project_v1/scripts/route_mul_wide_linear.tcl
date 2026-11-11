set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports wide_linear]
set capture [expr {[info exists ::env(HQC_WIDE_FAST_CAPTURE)] && $::env(HQC_WIDE_FAST_CAPTURE) eq "1"}]
if {$capture} { append out _fast }
set packed [expr {[info exists ::env(HQC_WIDE_PACKED_ROWS)] && $::env(HQC_WIDE_PACKED_ROWS) eq "1"}]
if {$packed} {
    if {!$capture} { error "PackedRows requires fast capture" }
    append out _packed
}
set lanes 8
if {[info exists ::env(HQC_WIDE_LANES)]} { set lanes $::env(HQC_WIDE_LANES) }
if {$lanes ni {8 16}} { error "LANES must be 8 or 16" }
if {$lanes != 8} { append out _l$lanes }
file mkdir $out
cd $out
set_property verilog_define HQC_VIVADO [current_fileset]
foreach f {mem/hqc_bram_sdpram.sv mem/hqc_mul_wide_linear_banks.sv core/hqc_mul_wide_linear.sv} {
    read_verilog -sv [file join $root src rtl $f]
}
read_verilog -sv [file join $root sim hqc_wide_linear_timing_top.sv]
synth_design -top hqc_wide_linear_timing_top -part xc7a200tfbg484-3 \
    -generic [list FAST_CAPTURE=$capture PACKED_ROWS=$packed LANES=$lanes] \
    -mode out_of_context -flatten_hierarchy rebuilt \
    -max_dsp 0 -directive AreaOptimized_high
create_clock -name core -period 8 [get_ports clk]
create_clock -name fast -period 4 -waveform {2 4} [get_ports clk_fast]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y1 [get_ports clk_fast]
report_utilization -hierarchical -file hierarchy_synth.rpt
report_ram_utilization -file ram_synth.rpt
if {[info exists ::env(HQC_WIDE_SYNTH_ONLY)] && $::env(HQC_WIDE_SYNTH_ONLY) eq "1"} { exit }
opt_design
place_design -directive Explore
phys_opt_design -directive Explore
route_design -directive Explore
report_utilization -hierarchical -file hierarchy_route.rpt
report_timing_summary -delay_type min_max -file timing_route.rpt
report_route_status -file route_status.rpt
write_checkpoint -force post_route.dcp
