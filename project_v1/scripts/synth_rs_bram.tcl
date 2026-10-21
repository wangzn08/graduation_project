# Standalone area check for the coefficient-collocated RS prototype.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports rs_bram]
file mkdir $out
set_property verilog_define {HQC_VIVADO} [current_fileset]
foreach path {core/gf256_mul.sv core/gf256_inv.sv mem/hqc_rs_coeff_rf.sv codec/hqc_rs_bram.sv} {
    read_verilog -sv [file join $root src rtl $path]
}
synth_design -top hqc_rs_bram -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0
create_clock -name clk -period 10.000 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy.rpt]
report_ram_utilization -file [file join $out ram.rpt]
report_timing_summary -file [file join $out timing.rpt]
report_drc -file [file join $out drc.rpt]
set dsps [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]
set latches [get_cells -quiet -hierarchical -filter {REF_NAME =~ LD*}]
if {[llength $dsps] || [llength $latches]} { error "RS prototype DSP/latch gate failed" }
write_checkpoint -force [file join $out post_synth.dcp]
