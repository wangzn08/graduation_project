set root [file normalize [file join [file dirname [info script]] ..]]
set dir [file join $root reports thesis_v51 root_grid_vectors]
set tag [expr {$argc ? [lindex $argv 0] : "baseline"}]
if {$argc > 1 || ![regexp {^[a-z0-9_]+$} $tag]} { error "Invalid root-grid OOC report tag" }
set out [file join $root reports thesis_v51 [expr {$tag eq "baseline" ? "vivado_root_grid_ooc" : "vivado_root_grid_ooc_$tag"}]]
file mkdir $out
cd $dir
foreach source {src/rtl/core/gf256_mul_decode_bilinear_exp.sv src/rtl/core/gf256_inv.sv
                src/rtl/codec/hqc_wb_recover_root_grid.sv sim/hqc_root_grid_ooc.sv} {
    read_verilog -sv [file join $root $source]
}
synth_design -top hqc_root_grid_ooc -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0
create_clock -name clk -period [expr {1000.0/175.0}] [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
opt_design
place_design -directive Explore
phys_opt_design -directive Explore
route_design -directive Explore
report_utilization -file [file join $out utilization_route.rpt]
report_timing_summary -delay_type min_max -report_unconstrained -file [file join $out timing_route.rpt]
report_route_status -file [file join $out route_status.rpt]
write_checkpoint -force [file join $out post_route.dcp]
