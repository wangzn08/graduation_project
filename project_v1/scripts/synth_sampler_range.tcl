# Paired standalone synthesis of the serial and pipelined range implementations.
set root [file normalize [file join [file dirname [info script]] ..]]
set range_pipeline $::env(HQC_RANGE_PIPELINE)
set variant [expr {$range_pipeline ? "pipeline" : "baseline"}]
set reports [file join $root reports sampler_range $variant]
file mkdir $reports
read_verilog -sv [file join $root src rtl common hqc_kem_pkg.sv]
read_verilog -sv [file join $root src rtl sampler hqc_fast_range_const.sv]
read_verilog -sv [file join $root src rtl sampler hqc_sampler_fast.sv]
synth_design -top hqc_sampler_fast -generic RANGE_PIPELINE=$range_pipeline \
    -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0
create_clock -name clk -period 6.667 [get_ports clk]
report_utilization -file [file join $reports utilization.rpt]
report_utilization -hierarchical -file [file join $reports hierarchy.rpt]
report_timing_summary -delay_type min_max -max_paths 10 -file [file join $reports timing.rpt]
if {[llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]]} {
    error "Sampler range experiment inferred DSP"
}
