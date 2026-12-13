set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir [file join $root build]
cd [file join $root build]
set part xc7a200tfbg484-3
create_project -in_memory -part $part
read_verilog ../rtl/shared/multiplier/hqc_fir9_window.v
read_verilog ../rtl/shared/multiplier/hqc_mul_fir.v
set f [open fir_release.xdc w]
puts $f {create_clock -name clk -period 8.000 [get_ports clk]}
puts $f {set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]}
close $f
read_xdc fir_release.xdc
synth_design -mode out_of_context -top hqc_mul_fir -part $part -generic TAPS=2 -generic NATIVE_LOAD=1 -generic ONE_STORE=1 -generic SERIAL_RESULT=1 -generic MAX_W=76 -generic READ_AHEAD=2 -generic RESIDENT_PRODUCT=1 -generic STREAM_RESULT_PORT=1 -generic WINDOW_MODE=1
opt_design
place_design
phys_opt_design
route_design
report_timing_summary -file fir_release_timing.rpt
report_utilization -file fir_release_area.rpt
report_route_status -file fir_release_route.rpt
write_checkpoint -force fir_release_routed.dcp
