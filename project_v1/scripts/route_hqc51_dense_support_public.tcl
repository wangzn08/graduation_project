if {$argc > 1 || ($argc == 1 && [lindex $argv 0] ni {copied retained flags packed})} {
    error "Select copied, retained, flags or packed"
}
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports thesis_v51 vivado_dense_support_public]
set top hqc51_dense_support_public
if {$argc == 1} {
    set variant [lindex $argv 0]
    set out [file join $root reports thesis_v51 vivado_dense_support_$variant]
    set top hqc51_dense_support_chain_ooc
    set defines {}
    if {$variant ne "copied"} { lappend defines HQC_SUPPORT2_RETAIN_SLOTS }
    if {$variant in {flags packed}} { lappend defines HQC_SUPPORT2_RETAIN_FLAGS }
    if {$variant eq "packed"} { lappend defines HQC_DENSE_LUT6_REDUCE }
    if {[llength $defines]} { set_property verilog_define $defines [current_fileset] }
    foreach file {hqc_fast_range_const.sv hqc_support2_public_scan.sv} {
        read_verilog -sv [file join $root src rtl sampler $file]
    }
    read_verilog -sv [file join $root sim hqc51_dense_support_chain_ooc.sv]
}
file mkdir $out
read_verilog -sv [file join $root src rtl sampler hqc51_dense_support_public.sv]
synth_design -top $top -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0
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
