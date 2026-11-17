# Complete standalone bounded RS decoder, not complete RM/RS or production KEM.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports rs_online]
set vectors [file normalize [file join $root reports wb_anchor_vectors]]
file mkdir $out
set generic {}
foreach {key filename} {MATRIX_FILE anchor_matrix.mem METADATA_FILE point_metadata.mem POLYNOMIAL_FILE anchor_polynomial.mem OUTPUT_METADATA_FILE output_metadata.mem} {
    set path [file join $vectors $filename]
    if {![file exists $path]} { error "Run run_modelsim_rs_online.ps1 to generate $filename" }
    lappend generic ${key}=\"${path}\"
}
create_project -in_memory -part xc7a200tfbg484-3
foreach path {core/gf256_mul.sv core/gf256_inv.sv codec/hqc_wb_anchor.sv codec/hqc_wb_basis_retire.sv codec/hqc_wb_stream_front.sv codec/hqc_wb_recover.sv codec/hqc_rs_online.sv} {
    read_verilog -sv [file join $root src rtl $path]
}
synth_design -top hqc_rs_online -part xc7a200tfbg484-3 -mode out_of_context \
    -max_dsp 0 -flatten_hierarchy rebuilt -generic $generic
create_clock -name clk -period 8.000 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
report_ram_utilization -file [file join $out ram_synth.rpt]
report_timing_summary -file [file join $out timing_synth.rpt]
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {
    error "Online RS DSP/latch gate failed"
}
write_checkpoint -force [file join $out post_synth.dcp]
