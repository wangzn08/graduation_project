set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports funnel_fold2]
file mkdir $out
create_project -in_memory -part xc7a200tfbg484-3
read_verilog -sv [file join $root src rtl mem hqc_funnel_clock.sv]
read_verilog -sv [file join $root src rtl core hqc_funnel8_fold2.sv]
read_verilog -sv [file join $root sim hqc_funnel8_fold2_ooc.sv]
synth_design -top hqc_funnel8_fold2_ooc -mode out_of_context -max_dsp 0 -directive AreaOptimized_high
create_clock -name clk -period 8.000 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
report_utilization -file [file join $out utilization_synth.rpt]
write_checkpoint -force [file join $out post_synth.dcp]
opt_design
place_design -directive Explore
phys_opt_design -directive Explore
route_design -directive Explore
report_utilization -file [file join $out utilization_route.rpt]
report_timing_summary -delay_type min_max -max_paths 10 -file [file join $out timing_route.rpt]
report_clock_interaction -file [file join $out clock_interaction.rpt]
check_timing -verbose -file [file join $out check_timing.rpt]
report_drc -file [file join $out drc.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set setup [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]
set hold [get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]
set dsp [llength [get_cells -hier -quiet -filter {REF_NAME =~ DSP48*}]]
set latches [llength [get_cells -hier -quiet -filter {REF_NAME =~ LD*}]]
set f [open [file join $out gate.txt] w]
puts $f "PERIOD_NS=8.000\nWNS_NS=$setup\nWHS_NS=$hold\nDSP=$dsp\nLATCH=$latches"
puts $f "SCOPE=ISOLATED_FUNNEL_NOT_WHOLE_KEM_NOT_BOARD_IO"
close $f
if {$setup<0 || $hold<0 || $dsp || $latches} {error "Fold2 physical feasibility gate failed"}
