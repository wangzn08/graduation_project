# Standalone area/timing experiment; this module is not in the production filelist.
set root [file normalize [file join [file dirname [info script]] ..]]
set reports [file join $root reports fast_range_const]
file mkdir $reports
read_verilog -sv [file join $root src rtl sampler hqc_fast_range_const.sv]
synth_design -top hqc_fast_range_const -part xc7a200tfbg484-3 \
    -mode out_of_context -max_dsp 0
create_clock -name clk -period 6.667 [get_ports clk]
report_utilization -file [file join $reports utilization.rpt]
report_timing_summary -delay_type min_max -max_paths 10 -file [file join $reports timing.rpt]
if {[llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]]} {
    error "Range unit inferred DSP"
}
