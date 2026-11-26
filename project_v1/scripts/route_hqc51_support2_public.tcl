if {$argc != 1 || [lindex $argv 0] ni {0 1 2 3}} { error "Specify retirement mode (0, 1, 2 or 3)" }
set mode [lindex $argv 0]
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports thesis_v51 vivado_support2_public_fast$mode]
file mkdir $out
set_property verilog_define HQC_RANGE_CSA [current_fileset]
foreach file {hqc_fast_range_const.sv hqc_support2_public_scan.sv} {
    read_verilog -sv [file join $root src rtl sampler $file]
}
read_verilog -sv [file join $root sim hqc_support2_public_ooc.sv]
set generics [list FAST_READ=[expr {$mode == 1}] STREAM_RETIRE=[expr {$mode >= 2}] SINGLE_PREFETCH=[expr {$mode == 3}]]
synth_design -top hqc_support2_public_ooc -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0 -generic $generics
create_clock -name clk -period [expr {1000.0/175.0}] [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
report_utilization -file [file join $out utilization_synth.rpt]
opt_design
place_design -directive Explore
phys_opt_design -directive Explore
route_design -directive Explore
report_utilization -file [file join $out utilization_route.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
report_route_status -file [file join $out route_status.rpt]
