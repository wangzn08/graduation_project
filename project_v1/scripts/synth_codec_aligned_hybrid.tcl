# Complete independent codec. Native 8 ns timing includes both clock edges.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports codec_aligned_hybrid_v1]
file mkdir $out
set filelist [file join $root scripts codec_aligned_hybrid_sources.f]
set handle [open $filelist r]
set paths [split [string trim [read $handle]] "\n"]
close $handle
set source_paths {}
foreach path $paths {
    set path [string trim $path]
    if {![regexp {^(core|codec)/[a-z0-9_]+\.sv$} $path]} {error "Unexpected source: $path"}
    lappend source_paths [file join $root src rtl $path]
}
set generic {}
set rom_paths {}
foreach {key filename} {MATRIX_FILE anchor_matrix.mem METADATA_FILE point_metadata.mem POLYNOMIAL_FILE anchor_polynomial.mem OUTPUT_METADATA_FILE output_metadata.mem} {
    set path [file join $root reports wb_anchor_vectors $filename]
    if {![file exists $path]} {error "Run run_modelsim_codec_aligned_hybrid.ps1 first"}
    lappend generic ${key}=\"${path}\"
    lappend rom_paths $path
}
create_project -in_memory -part xc7a200tfbg484-3
set_property verilog_define {HQC_RANK_BUDGET HQC_DIRECT_RECOVERY} [current_fileset]
foreach path $source_paths {read_verilog -sv $path}
set identity [open [file join $out source_identity.tsv] w]
puts $identity "role\tpath\tgit_blob"
foreach path $source_paths {puts $identity "rtl\t$path\t[string trim [exec git -C $root hash-object -- $path]]"}
foreach path $rom_paths {puts $identity "rom\t$path\t[string trim [exec git -C $root hash-object -- $path]]"}
foreach path [list [info script] [file join $root scripts codec_aligned_hybrid_sources.ps1]] {
    set path [file normalize $path]
    puts $identity "script\t$path\t[string trim [exec git -C $root hash-object -- $path]]"
}
puts $identity "filelist\t$filelist\t[string trim [exec git -C $root hash-object -- $filelist]]"
close $identity
set config [open [file join $out source_configuration.txt] w]
puts $config "TOP=hqc_codec_aligned\nPART=xc7a200tfbg484-3\nPERIOD_NS=8\nDEFINES=HQC_RANK_BUDGET HQC_DIRECT_RECOVERY\nGENERIC=$generic"
close $config
synth_design -top hqc_codec_aligned -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0 -flatten_hierarchy rebuilt -generic $generic
create_clock -name clk -period 8.000 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
report_ram_utilization -file [file join $out ram_synth.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_synth.rpt]
write_checkpoint -force [file join $out post_synth.dcp]
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {error "Codec DSP/latch gate failed"}
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
opt_design
place_design
phys_opt_design
route_design
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
report_ram_utilization -file [file join $out ram_route.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
report_route_status -file [file join $out route_status.rpt]
report_drc -checks {MDRV-1 LUTLP-1} -file [file join $out drc_route.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set utilization [report_utilization -hierarchical -return_string]
if {![regexp {\|\s+hqc_codec_aligned\s+\|\s+\(top\)\s+\|\s+([0-9]+)} $utilization -> lut]} {error "Cannot read complete-codec LUT"}
set setup [get_property SLACK [get_timing_paths -quiet -delay_type max -max_paths 1]]
set hold [get_property SLACK [get_timing_paths -quiet -delay_type min -max_paths 1]]
if {$setup eq "" || $hold eq "" || $setup<0 || $hold<0} {error "Codec 125 MHz setup/hold gate failed"}
if {[llength [get_drc_violations -quiet]]} {error "Codec DRC gate failed"}
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {error "Routed DSP/latch gate failed"}
if {$lut>3000} {error "Complete-codec 3000 LUT gate failed: $lut"}
