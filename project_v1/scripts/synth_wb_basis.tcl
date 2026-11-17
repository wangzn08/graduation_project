# Independent kernel only. Not a complete codec area result.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports wb_basis]
file mkdir $out
create_project -in_memory -part xc7a200tfbg484-3
foreach path {core/gf256_mul.sv core/gf256_inv.sv codec/hqc_wb_basis_retire.sv} {
    read_verilog -sv [file join $root src rtl $path]
}
synth_design -top hqc_wb_basis_retire -part xc7a200tfbg484-3 -mode out_of_context \
    -max_dsp 0 -flatten_hierarchy rebuilt
create_clock -name clk -period 8.000 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
report_ram_utilization -file [file join $out ram_synth.rpt]
report_timing_summary -file [file join $out timing_synth.rpt]
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {
    error "WB kernel DSP/latch gate failed"
}
write_checkpoint -force [file join $out post_synth.dcp]
