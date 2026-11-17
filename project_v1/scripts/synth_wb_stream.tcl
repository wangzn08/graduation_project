# Input conversion + FIFO + online basis, not complete RS recovery.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports wb_stream]
set matrix [file normalize [file join $root reports wb_anchor_vectors anchor_matrix.mem]]
set metadata [file normalize [file join $root reports wb_anchor_vectors point_metadata.mem]]
if {![file exists $matrix] || ![file exists $metadata]} {
    error "Generate C-checked constants using run_modelsim_wb_stream.ps1 first"
}
file mkdir $out
create_project -in_memory -part xc7a200tfbg484-3
foreach path {core/gf256_mul.sv core/gf256_inv.sv codec/hqc_wb_anchor.sv codec/hqc_wb_basis_retire.sv codec/hqc_wb_stream_front.sv} {
    read_verilog -sv [file join $root src rtl $path]
}
synth_design -top hqc_wb_stream_front -part xc7a200tfbg484-3 -mode out_of_context \
    -max_dsp 0 -flatten_hierarchy rebuilt \
    -generic [list MATRIX_FILE=\"${matrix}\" METADATA_FILE=\"${metadata}\"]
create_clock -name clk -period 8.000 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
report_ram_utilization -file [file join $out ram_synth.rpt]
report_timing_summary -file [file join $out timing_synth.rpt]
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {
    error "WB stream DSP/latch gate failed"
}
write_checkpoint -force [file join $out post_synth.dcp]
