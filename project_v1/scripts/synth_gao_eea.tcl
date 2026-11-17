# EEA control kernel only; full offline decoder comparison remains separate.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports gao_eea]
file mkdir $out
set modulus [file join $root reports wb_anchor_vectors gao_modulus.mem]
if {![file exists $modulus]} {error "Run run_modelsim_gao_eea.ps1 first"}
create_project -in_memory -part xc7a200tfbg484-3
foreach path {core/gf256_mul.sv core/gf256_inv.sv codec/hqc_gao_eea.sv} {
    read_verilog -sv [file join $root src rtl $path]
}
synth_design -top hqc_gao_eea -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0 -flatten_hierarchy rebuilt -generic MODULUS_FILE=\"${modulus}\"
create_clock -name clk -period 8.000 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
report_ram_utilization -file [file join $out ram_synth.rpt]
report_timing_summary -file [file join $out timing_synth.rpt]
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {error "Gao EEA DSP/latch gate failed"}
write_checkpoint -force [file join $out post_synth.dcp]
