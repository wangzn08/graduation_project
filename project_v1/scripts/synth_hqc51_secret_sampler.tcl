if {$argc ni {1 2} || [lindex $argv 0] ni {0 32 64}} {
    error "Usage: -tclargs LIMB_W ?route-clock-ns?"
}
set limb [lindex $argv 0]
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports thesis_v51 secret_sampler vivado_$limb]
file mkdir $out
set_property verilog_define HQC_RANGE_CSA [current_fileset]
foreach file {hqc_fast_range_const.sv hqc_support2_public_scan.sv} {
    read_verilog -sv [file join $root src rtl sampler $file]
}
read_verilog -sv [file join $root sim hqc51_secret_sampler_ooc.sv]
synth_design -top hqc51_secret_sampler_ooc -generic LIMB_W=$limb \
    -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0
set period [expr {$argc==2 ? [lindex $argv 1] : 1000.0/175.0}]
create_clock -name clk -period $period [get_ports clk]
report_utilization -file [file join $out utilization.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing.rpt]
if {[llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]]} {
    error "Sampler inferred a DSP"
}
if {$argc==2} {
    set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
    opt_design
    place_design
    route_design
    report_route_status -file [file join $out route_status.rpt]
    report_utilization -file [file join $out utilization_route.rpt]
    report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
}
puts "SECRET_SAMPLER_VIVADO_PASS limb=$limb"
