# Leaf screening only; not a complete-codec acceptance report.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports encode_rom_leaf]
file mkdir $out
create_project -in_memory -part xc7a200tfbg484-3
read_verilog -sv [file join $root src rtl codec hqc_codec_encode_rom.sv]
synth_design -top hqc_codec_encode_rom -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0
create_clock -name clk -period 8 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
report_ram_utilization -file [file join $out ram_synth.rpt]
write_checkpoint -force [file join $out post_synth.dcp]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
opt_design
place_design
phys_opt_design
route_design
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set setup [get_property SLACK [get_timing_paths -quiet -delay_type max -max_paths 1]]
set hold [get_property SLACK [get_timing_paths -quiet -delay_type min -max_paths 1]]
if {$setup eq "" || $hold eq "" || $setup<0 || $hold<0} {error "ROM encoder leaf timing failed"}
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {error "ROM encoder primitive gate failed"}
