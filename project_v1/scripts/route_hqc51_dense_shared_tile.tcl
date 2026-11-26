if {$argc != 1 || [lindex $argv 0] ni {32 128}} {
    error "Select a supported chunk width (32 or 128)"
}
set width [lindex $argv 0]
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports thesis_v51 vivado_dense_shared_w$width]
file mkdir $out
foreach file {hqc51_dense_leaf_probe.sv hqc51_dense_shared_tile.sv} {
    read_verilog -sv [file join $root sim $file]
}
synth_design -top hqc51_dense_shared_tile_ooc -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0 -generic W=$width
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
