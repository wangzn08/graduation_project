set root [file normalize [file join [file dirname [info script]] ..]]
if {$argc > 3 || ($argc >= 1 && [lindex $argv 0] ni {4 8 16 32}) ||
    ($argc == 2 && [lindex $argv 1] ni {32 64 128 256}) ||
    ($argc == 3 && ([lindex $argv 1] != 96 || [lindex $argv 2] ni {toom3 binary}))} {
    error "Specify supported base and word widths"
}
set base [expr {$argc == 0 ? 16 : [lindex $argv 0]}]
set width [expr {$argc >= 2 ? [lindex $argv 1] : 128}]
set tag [expr {$width != 128 ? "dense_leaf_w${width}_base$base" :
    ($base == 16 ? "dense_leaf_probe" : "dense_leaf_base$base")}]
set out [file join $root reports thesis_v51 vivado_$tag]
set top hqc51_dense_leaf_ooc
set generics [list W=$width BASE=$base]
if {$width == 96} {
    set kind [lindex $argv 2]
    set out [file join $root reports thesis_v51 vivado_dense96_${kind}_base$base]
    set top hqc51_dense96_ooc
    set generics [list BASE=$base TOOM3=[expr {$kind eq "toom3"}]]
    read_verilog -sv [file join $root sim hqc51_dense_toom3_probe.sv]
}
file mkdir $out
read_verilog -sv [file join $root sim hqc51_dense_leaf_probe.sv]
synth_design -top $top -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0 -generic $generics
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
