# Standalone area check for the coefficient-collocated RS prototype.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports rs_bram]
set audit [expr {[info exists ::env(HQC_RS_PAIR_AUDIT)] && $::env(HQC_RS_PAIR_AUDIT) eq "1"}]
set defines {HQC_VIVADO}
if {[info exists ::env(HQC_RS_PAIR_DEN)] && $::env(HQC_RS_PAIR_DEN) eq "1"} {
    append out _pair
    lappend defines HQC_RS_PAIR_DEN
}
if {[info exists ::env(HQC_RS_PAIR_COMPACT)] && $::env(HQC_RS_PAIR_COMPACT) eq "1"} {
    append out _compact
    lappend defines HQC_RS_PAIR_COMPACT
}
if {$audit} { append out _audit }
file mkdir $out
set_property verilog_define $defines [current_fileset]
foreach path {core/gf256_mul.sv core/gf256_inv.sv mem/hqc_rs_coeff_rf.sv codec/hqc_rs_bram.sv} {
    read_verilog -sv [file join $root src rtl $path]
}
synth_design -top hqc_rs_bram -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0
create_clock -name clk -period [expr {$audit ? 8.0 : 10.0}] [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy.rpt]
report_ram_utilization -file [file join $out ram.rpt]
report_timing_summary -file [file join $out timing.rpt]
report_drc -file [file join $out drc.rpt]
set dsps [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]
set latches [get_cells -quiet -hierarchical -filter {REF_NAME =~ LD*}]
if {[llength $dsps] || [llength $latches]} { error "RS prototype DSP/latch gate failed" }
write_checkpoint -force [file join $out post_synth.dcp]
if {$audit} {
    cd $out
    set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
    opt_design
    place_design -directive Explore
    phys_opt_design -directive Explore
    route_design -directive Explore
    report_utilization -hierarchical -file hierarchy_route.rpt
    report_timing_summary -delay_type min_max -file timing_route.rpt
    report_route_status -file route_status.rpt
    write_checkpoint -force post_route.dcp
}
