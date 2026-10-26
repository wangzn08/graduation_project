set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
open_project [file join $root project_v1.xpr]

set old_sources [get_files -quiet -of_objects [get_filesets sources_1]]
if {[llength $old_sources] > 0} { remove_files -quiet $old_sources }
set old_utils [get_files -quiet -of_objects [get_filesets utils_1]]
if {[llength $old_utils] > 0} { remove_files -quiet $old_utils }

set ordered [list \
    [file join $root src rtl common hqc_kem_pkg.sv] \
    [file join $root src rtl hash hqc_keccak_round.sv] \
    [file join $root src rtl hash hqc_sponge_fast.sv] \
    [file join $root src rtl sampler hqc_sampler_fast.sv] \
    [file join $root src rtl mem hqc_vec128_bram.sv] \
    [file join $root src rtl mem hqc_vec128_interleaved8.sv] \
    [file join $root src rtl mem hqc_mul_idx_store8.sv] \
    [file join $root src rtl mem hqc_kem_mem128.sv] \
    [file join $root src rtl core hqc_sparse_mul_b128_l8.sv] \
    [file join $root src rtl core gf256_mul.sv] \
    [file join $root src rtl core gf256_inv.sv] \
    [file join $root src rtl codec hqc_rs_fast.sv] \
    [file join $root src rtl mem hqc_rs_coeff_rf.sv] \
    [file join $root src rtl codec hqc_rs_bram.sv] \
    [file join $root src rtl codec hqc_rm_fast.sv] \
    [file join $root src rtl codec hqc_codec_fast.sv] \
    [file join $root src rtl top hqc_hash_msg_stream.sv] \
    [file join $root src rtl top hqc_kem_seq_fast.sv] \
    [file join $root src rtl top hqc_kem_fast_core.sv] \
    [file join $root src rtl top hqc_kem_top.sv]]
add_files -norecurse -fileset sources_1 $ordered
set_property file_type SystemVerilog [get_files -of_objects [get_filesets sources_1]]
set selected_top hqc_kem_top
if {[info exists ::env(HQC_TOP)]} { set selected_top $::env(HQC_TOP) }
set_property top $selected_top [get_filesets sources_1]
set_property top_auto_set 0 [get_filesets sources_1]
if {$selected_top eq "hqc_kem_top" || $selected_top eq "hqc_kem_fast_core"} {
    set_property generic {P=2} [get_filesets sources_1]
} else {
    set_property generic {} [get_filesets sources_1]
}

set xdc [file join $root constraints hqc_kem_top.xdc]
if {[llength [get_files -quiet $xdc]] == 0} {
    add_files -norecurse -fileset constrs_1 $xdc
}
set_property target_constrs_file $xdc [get_filesets constrs_1]

if {![info exists ::env(HQC_SETUP_SHA256)] || $::env(HQC_SETUP_SHA256) eq ""} {
    error "HQC_SETUP_SHA256 must be set by run_vivado.ps1"
}
set reports_dir [file join $root reports]
file mkdir $reports_dir
set provenance [open [file join $reports_dir source_provenance_manifest.txt] w]
puts $provenance "SETUP_SHA256=$::env(HQC_SETUP_SHA256)"
puts $provenance "PROJECT_ROOT=[file normalize $root]"
puts $provenance "TOP=$selected_top"
foreach source [get_files -quiet -of_objects [get_filesets sources_1]] {
    puts $provenance "SOURCE=[file normalize $source]"
}
foreach constraint [get_files -quiet -of_objects [get_filesets constrs_1]] {
    puts $provenance "CONSTRAINT=[file normalize $constraint]"
}
close $provenance

set_property STEPS.SYNTH_DESIGN.ARGS.MAX_DSP 0 [get_runs synth_1]
# Area iterations change memory topology frequently. Reusing the previous DCP
# can crash Vivado while it tries to mimic an incompatible hierarchy and also
# makes before/after utilization less reproducible.
set_property AUTO_INCREMENTAL_CHECKPOINT 0 [get_runs synth_1]
set_property INCREMENTAL_CHECKPOINT "" [get_runs synth_1]
set_property -name {STEPS.SYNTH_DESIGN.ARGS.MORE OPTIONS} \
    -value {-mode out_of_context} -objects [get_runs synth_1]
set_property STEPS.SYNTH_DESIGN.ARGS.FLATTEN_HIERARCHY rebuilt [get_runs synth_1]

# The 150 MHz closure is routing dominated. Pin the implementation
# recipe so batch runs do not depend on the GUI's current strategy selection.
set impl_run [get_runs impl_1]
set_property STRATEGY Performance_ExplorePostRoutePhysOpt $impl_run
set_property AUTO_INCREMENTAL_CHECKPOINT 0 $impl_run
set_property INCREMENTAL_CHECKPOINT "" $impl_run
set_property STEPS.POST_ROUTE_PHYS_OPT_DESIGN.IS_ENABLED true $impl_run
set_property STEPS.POST_ROUTE_PHYS_OPT_DESIGN.ARGS.DIRECTIVE Explore $impl_run
update_compile_order -fileset sources_1
close_project
