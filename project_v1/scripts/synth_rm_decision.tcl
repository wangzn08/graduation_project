# Isolated decision-only terminal kernels and fresh controls.
set root [file normalize [file join [file dirname [info script]] ..]]
foreach cfg {{base16 16 1 0 0} {fast32 32 0 1 0} {term1 16 0 1 1} {term2 16 0 1 2} {term2_fold 16 1 1 2} {term3 16 0 1 3} {term2_narrow8 8 0 1 2} {term3_narrow8 8 0 1 3} {term1_w8 16 0 1 1 8} {term2_narrow8_w8 8 0 1 2 8}} {
    lassign $cfg label lanes fold stream terminal width
    if {$width eq ""} { set width 10 }
    if {[info exists ::env(HQC_RM_DECISION_ONLY)] && $label ni $::env(HQC_RM_DECISION_ONLY)} { continue }
    create_project -in_memory -part xc7a200tfbg484-3
    set out [file join $root reports rm_decision $label]
    file mkdir $out
    read_verilog -sv [file join $root src rtl codec hqc_rm_fast.sv]
    synth_design -top hqc_rm_fast -part xc7a200tfbg484-3 -mode out_of_context \
        -flatten_hierarchy rebuilt -max_dsp 0 \
        -generic [list PEAK_LANES=$lanes FOLD_FHT=$fold STREAM_PEAK=$stream TERMINAL_BITS=$terminal TERMINAL_W=$width]
    create_clock -name clk -period 8.000 [get_ports clk]
    set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
    report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
    report_timing_summary -file [file join $out timing_synth.rpt]
    if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {
        error "DSP/latch gate failed for $label"
    }
    write_checkpoint -force [file join $out post_synth.dcp]
    close_project
}
