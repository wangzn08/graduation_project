set root [file normalize [file join [file dirname [info script]] ..]]
set variant [lindex $argv 0]
if {$variant ni {compact compact_lut compact_lut_pair compact_bilinear compact_bilinear_ctl compact_bilinear_anchor compact_bilinear_joint compact_shared_rotation compact_rm_pair_peak compact_rm_resident compact_rs_operands compact_rm_prefix_factored compact_rm_prefix_packed compact_shared_prefix_rom compact_shared_prefix_rom_tdp compact_shared_prefix_rom_rem compact_shared_prefix_rom_rem_early compact_shared_prefix_rom_rem_early_area compact_shared_prefix_rom_rem_early_pulse hybrid}} {error "Invalid decode-only variant"}
set out [file join $root reports codec_decode_${variant}_v1]
file mkdir $out
set manifest [expr {$variant eq "hybrid" ? "codec_aligned_hybrid_sources.f" : "codec_decode_compact_sources.f"}]
set fd [open [file join $root scripts $manifest] r]
set paths [split [string trim [read $fd]] \n]
close $fd
set part xc7a200tfbg484-3
create_project -in_memory -part $part
set defines {HQC_RANK_BUDGET HQC_DIRECT_RECOVERY}
if {$variant ne "hybrid"} {lappend defines HQC_QUOTIENT_FACTORED}
set factored_prefix [expr {$variant in {compact_rm_prefix_factored compact_rm_prefix_packed}}]
set early_overlay [string match compact_shared_prefix_rom_rem_early* $variant]
set overlay_remainder [expr {$early_overlay || $variant eq "compact_shared_prefix_rom_rem"}]
set explicit_tdp [expr {$overlay_remainder || $variant eq "compact_shared_prefix_rom_tdp"}]
set shared_prefix [expr {$explicit_tdp || $variant eq "compact_shared_prefix_rom"}]
set rs_operands [expr {$factored_prefix || $shared_prefix || $variant eq "compact_rs_operands"}]
set rm_pair_peak [expr {$rs_operands || $variant in {compact_rm_pair_peak compact_rm_resident}}]
set shared_rotation [expr {$rm_pair_peak || $variant eq "compact_shared_rotation"}]
if {$shared_rotation || $variant in {compact_bilinear_ctl compact_bilinear_joint}} {lappend defines HQC_DECODE_PREFETCH_CONTROL}
if {$shared_rotation || $variant in {compact_bilinear_anchor compact_bilinear_joint}} {lappend defines HQC_DECODE_ANCHOR_BRAM}
if {$shared_rotation || $variant eq "compact_bilinear_joint"} {lappend defines HQC_DECODE_GF_ENABLE}
if {$shared_rotation} {lappend defines HQC_DECODE_SHARE_ROTATION}
if {$rm_pair_peak} {lappend defines HQC_DECODE_RM_PAIR_PEAK}
if {$variant eq "compact_rm_resident"} {lappend defines HQC_DECODE_RM_STATIONARY_SOURCE}
if {$rs_operands} {lappend defines HQC_DECODE_RS_OPERAND_SHARE}
if {$variant eq "compact_rm_prefix_packed"} {lappend defines HQC_DECODE_PREFIX_PACKED}
if {$shared_prefix} {lappend defines HQC_DECODE_SHARE_PREFIX_ROM}
if {$explicit_tdp} {lappend defines HQC_DECODE_EXPLICIT_TDP}
if {$overlay_remainder} {lappend defines HQC_DECODE_OVERLAY_REMAINDER}
if {$early_overlay} {lappend defines HQC_DECODE_OVERLAY_EARLY_READ}
if {$variant eq "compact_shared_prefix_rom_rem_early_pulse"} {lappend defines HQC_DECODE_MAC_PULSE}
set_property verilog_define $defines [current_fileset]
foreach entry $paths {
    set entry [string trim $entry]
    if {![regexp {^(core|codec)/[a-z0-9_]+\.sv$} $entry]} {error "Invalid source path: $entry"}
    if {[string match compact_lut* $variant] && $entry eq "core/gf256_mul_rom_pair.sv"} {
        set entry core/gf256_mul_pair_lut_ff.sv
    }
    if {([string match compact_bilinear* $variant] || $shared_rotation) && $entry eq "core/gf256_mul_rom_pair.sv"} {
        set entry core/gf256_mul_decode_bilinear_exp.sv
    }
    if {$variant eq "compact_lut_pair" && $entry eq "codec/hqc_rm_prefix_rom8_compact.sv"} {
        set entry codec/hqc_rm_prefix_pair8_decode_exp.sv
    }
    if {$factored_prefix && $entry eq "codec/hqc_rm_prefix_rom8_compact.sv"} {
        set entry codec/hqc_rm_prefix_factored_decode_exp.sv
    }
    read_verilog -sv [file join $root src rtl $entry]
}
read_verilog -sv [file join $root src rtl codec hqc_decode_only.sv]
set generic {}
foreach {key file} {MATRIX_FILE anchor_matrix.mem METADATA_FILE point_metadata.mem POLYNOMIAL_FILE anchor_polynomial.mem OUTPUT_METADATA_FILE output_metadata.mem} {
    set path [file join $root reports wb_anchor_vectors $file]
    lappend generic ${key}=\"${path}\"
}
set strategy {}
if {$variant in {compact_shared_prefix_rom_rem_early_area compact_shared_prefix_rom_rem_early_pulse}} {set strategy {-directive AreaOptimized_high}}
synth_design -top hqc_decode_only -part $part -mode out_of_context -max_dsp 0 -flatten_hierarchy rebuilt -generic $generic {*}$strategy
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ hqc_codec_encode_only* || NAME =~ *u_encoder*}]]} {
    error "Encode logic present in decode-only implementation"
}
create_clock -name clk -period 8.000 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
write_checkpoint -force [file join $out post_synth.dcp]
opt_design
place_design
phys_opt_design
route_design
report_utilization -file [file join $out utilization_route.rpt]
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
report_ram_utilization -file [file join $out ram_route.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
check_timing -verbose -file [file join $out check_timing.rpt]
report_route_status -file [file join $out route_status.rpt]
report_drc -checks {MDRV-1 LUTLP-1} -file [file join $out drc_route.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set metrics [open [file join $out route_metrics.txt] w]
puts $metrics "VARIANT=$variant\nPART=$part\nPERIOD_NS=8.000\nDEFINES=$defines"
foreach {key delay} {WNS max WHS min} {
    puts $metrics "$key=[get_property SLACK [get_timing_paths -quiet -delay_type $delay -max_paths 1]]"
}
puts $metrics "DSP=[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48*}]]"
puts $metrics "LATCH=[llength [get_cells -quiet -hier -filter {REF_NAME =~ LD*}]]"
close $metrics
