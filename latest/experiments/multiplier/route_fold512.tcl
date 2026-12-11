# 独立布线半宽乘法器，使用与整机 MMCM 相同的 2 倍频及四分之一主周期相位。
set here [file normalize [file dirname [info script]]]
set root [file normalize [file join $here ../..]]
cd [file join $root build arch_trials]
set variant [expr {[llength $argv] ? [lindex $argv 0] : "fold512"}]
if {$variant ni {fold512 ring512 ring512_boundary}} {error "Expected fold512, ring512 or ring512_boundary"}
set period [expr {[llength $argv]>1 ? double([lindex $argv 1]) : 8.0}]
set label [expr {$period==8.0 ? $variant : [format "%s_%gm" $variant [expr {1000.0/$period}]]}]
create_project -in_memory -part xc7a200tfbg484-3
read_verilog -sv [list $here/hqc_ring512_accum.sv $here/hqc_fold512_accum.sv $here/hqc_mul_wide.sv]
set f [open ${label}_route.xdc w]
puts $f [format {create_clock -name clk -period %.4f [get_ports clk]} $period]
puts $f [format {create_clock -name clk_fast -period %.4f -waveform {%.4f %.4f} [get_ports clk_fast]} [expr {$period/2}] [expr {$period/4}] [expr {$period/2}]]
puts $f {set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]}
puts $f {set_property HD.CLK_SRC BUFGCTRL_X0Y1 [get_ports clk_fast]}
close $f
read_xdc ${label}_route.xdc
if {$variant eq "ring512_boundary"} {
    read_verilog -sv $here/hqc_ring512_boundary.sv
    synth_design -mode out_of_context -top hqc_ring512_boundary
} else {
    synth_design -mode out_of_context -top hqc_mul_wide -generic FOLD512=[expr {$variant eq "fold512" ? 1 : 2}]
}
opt_design
place_design
phys_opt_design
route_design
report_timing_summary -file ${label}_routed_timing.rpt
report_timing -max_paths 12 -file ${label}_paths.rpt
report_utilization -file ${label}_routed_area.rpt
report_route_status -file ${label}_route_status.rpt
