foreach label {original fixed} {
set part xc7a200tfbg484-3
create_project -in_memory -part $part
if {$label eq "original"} {read_verilog ../rtl/hqc_sparse_mul_b128_l8.v} else {read_verilog mul_probe_fixed.v}
set f [open mul_at.xdc w]
puts $f {create_clock -name clk -period 8.000 [get_ports clk]}
puts $f {set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]}
close $f
read_xdc mul_at.xdc
synth_design -mode out_of_context -top hqc_sparse_mul_b128_l8 -part $part -generic MAX_W=76 -generic READ_AHEAD=2 -generic RESIDENT_PRODUCT=1 -generic STREAM_RESULT_PORT=1 -generic WINDOW_MODE=1
report_utilization -file mul_probe_${label}_area.rpt
close_project
}
