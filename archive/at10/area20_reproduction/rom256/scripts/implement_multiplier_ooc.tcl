set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir [file join $root build]
cd [file join $root build]
set part xc7a200tfbg484-3
create_project -in_memory -part $part
read_verilog ../rtl/shared/multiplier/hqc_sparse_mul_b128_l8.v
set f [open mul_at.xdc w]
puts $f {create_clock -name clk -period 8.000 [get_ports clk]}
puts $f {set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]}
close $f
read_xdc mul_at.xdc
synth_design -mode out_of_context -top hqc_sparse_mul_b128_l8 -part $part -generic MAX_W=76 -generic READ_AHEAD=2 -generic RESIDENT_PRODUCT=1 -generic STREAM_RESULT_PORT=1 -generic WINDOW_MODE=1
opt_design
place_design
phys_opt_design
route_design
report_timing_summary -file mul_at_timing.rpt
report_utilization -file mul_at_area.rpt
report_route_status -file mul_at_route.rpt
write_checkpoint -force mul_at_routed.dcp
