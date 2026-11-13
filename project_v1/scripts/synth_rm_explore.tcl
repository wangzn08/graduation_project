# Isolated RM design-space comparison; never adds sources to the KEM project.
set root [file normalize [file join [file dirname [info script]] ..]]
foreach config {{base16 16 1 0} {stream16 16 1 1} {unfold16 16 0 1} {unfold32 32 0 1}} {
    lassign $config label lanes fold stream
    create_project -in_memory -part xc7a200tfbg484-3
    set out [file join $root reports rm_explore $label]
    file mkdir $out
    read_verilog -sv [file join $root src rtl codec hqc_rm_fast.sv]
    synth_design -top hqc_rm_fast -part xc7a200tfbg484-3 -mode out_of_context \
        -flatten_hierarchy rebuilt -max_dsp 0 \
        -generic [list PEAK_LANES=$lanes FOLD_FHT=$fold STREAM_PEAK=$stream]
    create_clock -name clk -period 8.000 [get_ports clk]
    report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
    report_timing_summary -file [file join $out timing_synth.rpt]
    report_drc -checks {MDRV-1 LUTLP-1} -file [file join $out drc.rpt]
    if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {
        error "DSP/latch gate failed for $label"
    }
    write_checkpoint -force [file join $out post_synth.dcp]
    close_project
}
