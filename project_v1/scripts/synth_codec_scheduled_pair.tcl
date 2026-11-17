# Independent bounded codec experiment; not the production KEM filelist.
set root [file normalize [file join [file dirname [info script]] ..]]
set paircarry [expr {[lsearch -exact $argv paircarry]>=0}]
set out [file join $root reports codec_scheduled_pair_dedicated]
set direct [expr {[llength $argv]>0 && [lindex $argv 0] eq "direct"}]
set ranked [expr {$direct || ([llength $argv]>0 && [lindex $argv 0] eq "ranked")}]
set gao_control [expr {[llength $argv]>0 && [lindex $argv 0] eq "gao"}]
if {$ranked} {set out [file join $root reports codec_scheduled_pair_dedicated_ranked]}
if {$gao_control} {set out [file join $root reports codec_scheduled_pair_gao]}
if {$direct} {set out [file join $root reports codec_scheduled_pair_v1]}
if {$paircarry} {set out [file join $root reports codec_scheduled_pair_paircarry_v2]}
file mkdir $out
set generic {}
set rom_paths {}
foreach {key filename} {MATRIX_FILE anchor_matrix.mem METADATA_FILE point_metadata.mem POLYNOMIAL_FILE anchor_polynomial.mem OUTPUT_METADATA_FILE output_metadata.mem} {
    set path [file join $root reports wb_anchor_vectors $filename]
    if {![file exists $path]} {error "Run run_modelsim_codec_online.ps1 first"}
    lappend generic ${key}=\"${path}\"
    lappend rom_paths $path
}
if {$gao_control} {
    foreach {key filename} {GAO_MATRIX_FILE gao_matrix.mem GAO_MODULUS_FILE gao_modulus.mem} {
        set path [file join $root reports wb_anchor_vectors $filename]
        if {![file exists $path]} {error "Run run_modelsim_codec_online.ps1 -GaoControl first"}
        lappend generic ${key}=\"${path}\"
        lappend rom_paths $path
    }
}
create_project -in_memory -part xc7a200tfbg484-3
if {$ranked} {set_property verilog_define {HQC_RANK_BUDGET} [current_fileset]}
if {$gao_control} {set_property verilog_define {HQC_GAO_CONTROL} [current_fileset]}
if {$direct} {set_property verilog_define {HQC_RANK_BUDGET HQC_DIRECT_RECOVERY} [current_fileset]}
if {$paircarry} {set_property verilog_define {HQC_RANK_BUDGET HQC_DIRECT_RECOVERY HQC_RM_PAIRCARRY} [current_fileset]}
set source_paths {core/gf256_mul.sv core/gf256_inv.sv codec/hqc_rm_stream8.sv codec/hqc_codec_encode_only.sv codec/hqc_wb_anchor.sv codec/hqc_wb_basis_retire.sv codec/hqc_wb_basis_ranked.sv codec/hqc_wb_stream_front.sv codec/hqc_wb_recover.sv codec/hqc_wb_direct_recover.sv codec/hqc_rs_online.sv codec/hqc_gao_interpolate.sv codec/hqc_gao_eea.sv codec/hqc_gao_recover.sv codec/hqc_rs_gao.sv codec/hqc_codec_scheduled_pair.sv}
lappend source_paths codec/hqc_rm_paircarry.sv codec/hqc_addsub9.sv
lappend source_paths codec/hqc_rm_stream8_prefill.sv
lappend source_paths core/gf256_mul_rom_phase.sv codec/hqc_rs_romphase.sv
lappend source_paths codec/hqc_wb_recover_romphase.sv
lappend source_paths codec/hqc_rm_stream8_compact.sv codec/hqc_rm_sdf8_bram.sv
lappend source_paths codec/hqc_wb_basis_bramcache.sv codec/hqc_wb_front_bramcache.sv codec/hqc_wb_recover_bramcache.sv codec/hqc_rs_bramphase.sv
lappend source_paths core/gf256_mul_rom_prescaled.sv codec/hqc_wb_recover_balanced.sv codec/hqc_rs_balanced.sv
lappend source_paths codec/hqc_wb_basis_prefetch.sv codec/hqc_wb_anchor_prefetch.sv codec/hqc_wb_front_prefetch.sv codec/hqc_rs_prefetch.sv codec/hqc_rm_stream8_prefetch.sv
lappend source_paths codec/hqc_rm_sdf8_registered.sv codec/hqc_rm_stream8_registered.sv
lappend source_paths codec/hqc_recovery_schedule.sv codec/hqc_wb_recover_scheduled.sv codec/hqc_rs_scheduled.sv
lappend source_paths core/gf256_mul_rom_pair.sv codec/hqc_wb_basis_scheduled.sv codec/hqc_wb_front_scheduled.sv codec/hqc_rs_scheduled_pair.sv
foreach path $source_paths {
    read_verilog -sv [file join $root src rtl $path]
}
set identity [open [file join $out source_identity.tsv] w]
puts $identity "role\tpath\tgit_blob"
foreach path $source_paths {
    set full [file join $root src rtl $path]
    puts $identity "rtl\t$full\t[string trim [exec git -C $root hash-object -- $full]]"
}
foreach path $rom_paths {
    puts $identity "rom\t$path\t[string trim [exec git -C $root hash-object -- $path]]"
}
foreach name {synth_codec_scheduled_pair.tcl postopt_codec_controls.tcl} {
    set full [file join $root scripts $name]
    puts $identity "script\t$full\t[string trim [exec git -C $root hash-object -- $full]]"
}
close $identity
set config [open [file join $out source_configuration.txt] w]
puts $config "TOP=hqc_codec_scheduled_pair\nPART=xc7a200tfbg484-3\nPERIOD_NS=8\nDEFINES=[get_property verilog_define [current_fileset]]\nGENERIC=$generic"
close $config
synth_design -top hqc_codec_scheduled_pair -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0 -flatten_hierarchy rebuilt -generic $generic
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
if {![regexp {\|\s+hqc_codec_scheduled_pair\s+\|\s+\(top\)\s+\|\s+([0-9]+)} $utilization -> lut_count]} {error "Cannot read codec LUT count"}
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
report_route_status -file [file join $out route_status.rpt]
report_drc -checks {MDRV-1 LUTLP-1} -file [file join $out drc_route.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set setup [get_property SLACK [get_timing_paths -quiet -delay_type max -max_paths 1]]
set hold [get_property SLACK [get_timing_paths -quiet -delay_type min -max_paths 1]]
if {$setup eq "" || $hold eq "" || $setup<0 || $hold<0} {error "Codec 8 ns timing gate failed"}
if {[llength [get_drc_violations -quiet]]} {error "Codec DRC gate failed"}
if {!$gao_control && $lut_count>6480} {error "Codec initial area gate failed: $lut_count LUT"}
if {$direct && $lut_count>5372} {error "Codec combined Gao comparison area gate failed: $lut_count LUT"}
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {error "Codec routed DSP/latch gate failed"}
