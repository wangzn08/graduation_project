# Independent bounded codec experiment; not the production KEM filelist.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports codec_online_dedicated]
set ranked [expr {[llength $argv]>0 && [lindex $argv 0] eq "ranked"}]
set gao_control [expr {[llength $argv]>0 && [lindex $argv 0] eq "gao"}]
if {$ranked} {set out [file join $root reports codec_online_dedicated_ranked]}
if {$gao_control} {set out [file join $root reports codec_gao_control]}
file mkdir $out
set generic {}
foreach {key filename} {MATRIX_FILE anchor_matrix.mem METADATA_FILE point_metadata.mem POLYNOMIAL_FILE anchor_polynomial.mem OUTPUT_METADATA_FILE output_metadata.mem} {
    set path [file join $root reports wb_anchor_vectors $filename]
    if {![file exists $path]} {error "Run run_modelsim_codec_online.ps1 first"}
    lappend generic ${key}=\"${path}\"
}
if {$gao_control} {
    foreach {key filename} {GAO_MATRIX_FILE gao_matrix.mem GAO_MODULUS_FILE gao_modulus.mem} {
        set path [file join $root reports wb_anchor_vectors $filename]
        if {![file exists $path]} {error "Run run_modelsim_codec_online.ps1 -GaoControl first"}
        lappend generic ${key}=\"${path}\"
    }
}
create_project -in_memory -part xc7a200tfbg484-3
if {$ranked} {set_property verilog_define {HQC_RANK_BUDGET} [current_fileset]}
if {$gao_control} {set_property verilog_define {HQC_GAO_CONTROL} [current_fileset]}
foreach path {core/gf256_mul.sv core/gf256_inv.sv codec/hqc_rm_fast.sv codec/hqc_codec_encode_only.sv codec/hqc_wb_anchor.sv codec/hqc_wb_basis_retire.sv codec/hqc_wb_basis_ranked.sv codec/hqc_wb_stream_front.sv codec/hqc_wb_recover.sv codec/hqc_rs_online.sv codec/hqc_gao_interpolate.sv codec/hqc_gao_eea.sv codec/hqc_gao_recover.sv codec/hqc_rs_gao.sv codec/hqc_codec_online.sv} {
    read_verilog -sv [file join $root src rtl $path]
}
synth_design -top hqc_codec_online -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0 -flatten_hierarchy rebuilt -generic $generic
create_clock -name clk -period 8.000 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
report_ram_utilization -file [file join $out ram_synth.rpt]
report_timing_summary -file [file join $out timing_synth.rpt]
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {error "Codec DSP/latch gate failed"}
write_checkpoint -force [file join $out post_synth.dcp]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
opt_design
place_design
phys_opt_design
route_design
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
set utilization [report_utilization -hierarchical -return_string]
if {![regexp {\|\s+hqc_codec_online\s+\|\s+\(top\)\s+\|\s+([0-9]+)} $utilization -> lut_count]} {error "Cannot read codec LUT count"}
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
report_route_status -file [file join $out route_status.rpt]
report_drc -checks {MDRV-1 LUTLP-1} -file [file join $out drc_route.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set setup [get_property SLACK [get_timing_paths -quiet -delay_type max -max_paths 1]]
set hold [get_property SLACK [get_timing_paths -quiet -delay_type min -max_paths 1]]
if {$setup eq "" || $hold eq "" || $setup<0 || $hold<0} {error "Codec 8 ns timing gate failed"}
if {[llength [get_drc_violations -quiet]]} {error "Codec DRC gate failed"}
if {!$gao_control && $lut_count>6480} {error "Codec initial area gate failed: $lut_count LUT"}
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {error "Codec routed DSP/latch gate failed"}
