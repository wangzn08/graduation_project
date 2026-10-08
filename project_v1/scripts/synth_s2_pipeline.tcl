set root [file normalize [file join [file dirname [info script]] ..]]
set reports [file join $root reports architecture_s2]
file mkdir $reports
set csv [open [file join $reports microcores.csv] w]
puts $csv "core,variant,lut_primitives,ff,dsp,ramb18,ramb36,synth_wns"
foreach item {{hqc_shift128_pipeline 0} {hqc_shift128_pipeline 1} {hqc_shift128_pipeline 2} {hqc_bank_rotate8_pipeline 0}} {
    lassign $item top variant
    create_project -in_memory -part xc7a200tfbg484-3
    read_verilog -sv [file join $root src rtl core ${top}.sv]
    set generic {}
    if {$top eq "hqc_shift128_pipeline"} {set generic [list VARIANT=$variant LANES=8]}
    synth_design -top $top -generic $generic -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0
    create_clock -period 6.667 [get_ports clk]
    # Ideal zero-delay boundaries are microbenchmark assumptions, not board IO.
    set_input_delay -clock [get_clocks clk] 0 [get_ports -filter {DIRECTION == IN && NAME != clk}]
    set_output_delay -clock [get_clocks clk] 0 [get_ports -filter {DIRECTION == OUT}]
    set tag ${top}_${variant}
    report_utilization -file [file join $reports ${tag}_utilization.rpt]
    report_timing_summary -file [file join $reports ${tag}_timing.rpt]
    set lut [llength [get_cells -hier -filter {REF_NAME =~ LUT*}]]
    set ff [llength [get_cells -hier -filter {REF_NAME =~ FD*}]]
    set dsp [llength [get_cells -hier -filter {REF_NAME =~ DSP*}]]
    set r18 [llength [get_cells -hier -filter {REF_NAME == RAMB18E1}]]
    set r36 [llength [get_cells -hier -filter {REF_NAME == RAMB36E1}]]
    set paths [get_timing_paths -max_paths 1]
    set wns "NA"
    if {[llength $paths]} {set wns [get_property SLACK $paths]}
    puts $csv "$top,$variant,$lut,$ff,$dsp,$r18,$r36,$wns"
    flush $csv
    if {$dsp != 0} {error "DSP gate failed"}
    close_project
}
close $csv
