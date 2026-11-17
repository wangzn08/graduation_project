# Offline control frontend only; no complete-Gao performance claim.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports gao_interpolate]
file mkdir $out
set matrix [file join $root reports wb_anchor_vectors gao_matrix.mem]
if {![file exists $matrix]} {error "Run run_modelsim_gao_interpolate.ps1 first"}
create_project -in_memory -part xc7a200tfbg484-3
read_verilog -sv [file join $root src rtl core gf256_mul.sv]
read_verilog -sv [file join $root src rtl codec hqc_gao_interpolate.sv]
synth_design -top hqc_gao_interpolate -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0 -flatten_hierarchy rebuilt -generic MATRIX_FILE=\"${matrix}\"
create_clock -name clk -period 8.000 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
report_ram_utilization -file [file join $out ram_synth.rpt]
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {error "Gao frontend DSP/latch gate failed"}
write_checkpoint -force [file join $out post_synth.dcp]
