set root [file normalize [file join [file dirname [info script]] ..]]
foreach config {{baseline 16 1 0 0} {stream_rm 16 1 1 0} {fast_rm 32 0 1 0} {fast_pair 32 0 1 1}} {
    lassign $config label lanes fold stream pair
    if {[info exists ::env(HQC_CODEC_EXPLORE_ONLY)] && $::env(HQC_CODEC_EXPLORE_ONLY) ne $label} { continue }
    create_project -in_memory -part xc7a200tfbg484-3
    set out [file join $root reports codec_explore $label]
    set span [expr {[info exists ::env(HQC_RS_ACTIVE_SPAN)] && $::env(HQC_RS_ACTIVE_SPAN) eq "1"}]
    if {$span} { append out _span }
    file mkdir $out
    set defines {HQC_VIVADO}
    if {$span} { lappend defines HQC_RS_ACTIVE_SPAN }
    if {$pair} { lappend defines HQC_RS_PAIR_DEN HQC_RS_PAIR_COMPACT }
    set_property verilog_define $defines [current_fileset]
    foreach path {core/gf256_mul.sv core/gf256_inv.sv mem/hqc_rs_coeff_rf.sv codec/hqc_rs_bram.sv codec/hqc_rm_fast.sv codec/hqc_codec_fast.sv} {
        read_verilog -sv [file join $root src rtl $path]
    }
    synth_design -top hqc_codec_fast -part xc7a200tfbg484-3 -mode out_of_context \
        -flatten_hierarchy rebuilt -max_dsp 0 \
        -generic [list RM_PEAK_LANES=$lanes RM_FOLD_FHT=$fold RM_STREAM_PEAK=$stream]
    create_clock -name clk -period 8.000 [get_ports clk]
    report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
    report_ram_utilization -file [file join $out ram.rpt]
    report_timing_summary -file [file join $out timing_synth.rpt]
    if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {
        error "DSP/latch gate failed for $label"
    }
    write_checkpoint -force [file join $out post_synth.dcp]
    close_project
}
