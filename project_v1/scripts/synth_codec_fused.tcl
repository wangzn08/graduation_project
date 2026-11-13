# Paired independent codec experiment. Defaults in production remain unchanged.
set root [file normalize [file join [file dirname [info script]] ..]]
foreach fused {0 1} {
    create_project -in_memory -part xc7a200tfbg484-3
    set out [file join $root reports codec_fused fused_$fused]
    file mkdir $out
    set_property verilog_define {HQC_VIVADO HQC_RS_ACTIVE_SPAN HQC_RS_PAIR_DEN HQC_RS_PAIR_COMPACT} [current_fileset]
    foreach path {core/gf256_mul.sv core/gf256_inv.sv mem/hqc_rs_coeff_rf.sv codec/hqc_rs_bram.sv codec/hqc_rm_fast.sv codec/hqc_codec_fast.sv} {
        read_verilog -sv [file join $root src rtl $path]
    }
    synth_design -top hqc_codec_fast -part xc7a200tfbg484-3 -mode out_of_context \
        -flatten_hierarchy rebuilt -max_dsp 0 \
        -generic [list RM_PEAK_LANES=32 RM_FOLD_FHT=0 RM_STREAM_PEAK=1 FUSED_DECODE=$fused]
    create_clock -name clk -period 8.000 [get_ports clk]
    report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
    report_ram_utilization -file [file join $out ram.rpt]
    report_timing_summary -file [file join $out timing_synth.rpt]
    if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {
        error "DSP/latch gate failed for fused=$fused"
    }
    write_checkpoint -force [file join $out post_synth.dcp]
    close_project
}
