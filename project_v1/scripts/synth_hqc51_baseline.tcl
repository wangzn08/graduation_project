set root [file normalize [file join [file dirname [info script]] ..]]
set variant [expr {$argc == 0 ? "baseline" : [lindex $argv 0]}]
set output_variant $variant
set shared_join [expr {$variant eq "shared_join"}]
if {$shared_join} {set variant ablation_joint_early_r2_mul_pair_h_direct_word_early_fold_query_fold_direct_x_release_s1fifo_commit}
set commit_overlap [expr {$variant in {ablation_joint_early_r2_mul_pair_h_direct_word_early_fold_query_fold_direct_x_release_s1fifo_commit ablation_joint_early_r2_mul_pair_h_direct_word_early_fold_query_fold_direct_x_s1fifo_commit}}]
if {$commit_overlap} { set variant [string range $variant 0 end-7] }
set s1_lookahead [expr {$variant in {ablation_joint_early_r2_mul_pair_h_direct_word_early_fold_query_fold_direct_x_release_s1fifo ablation_joint_early_r2_mul_pair_h_direct_word_early_fold_query_fold_direct_x_s1fifo}}]
set public_release [expr {$variant in {ablation_joint_early_r2_mul_pair_h_direct_word_early_fold_query_fold_direct_x_release ablation_joint_early_r2_mul_pair_h_direct_word_early_fold_query_fold_direct_x_release_s1fifo}}]
set direct_x [expr {$s1_lookahead || $public_release || $variant eq "ablation_joint_early_r2_mul_pair_h_direct_word_early_fold_query_fold_direct_x"}]
set query_fold [expr {$direct_x || $variant eq "ablation_joint_early_r2_mul_pair_h_direct_word_early_fold_query_fold"}]
set early_fold [expr {$query_fold || $variant eq "ablation_joint_early_r2_mul_pair_h_direct_word_early_fold"}]
set direct_word [expr {$early_fold || $variant eq "ablation_joint_early_r2_mul_pair_h_direct_word"}]
set pair_h [expr {$direct_word || $variant eq "ablation_joint_early_r2_mul_pair_h"}]
if {$pair_h} { set variant ablation_joint_early_r2_mul }
set ablation [expr {$variant in {ablation_control ablation_mul ablation_decode ablation_joint ablation_joint_split_bram ablation_joint_radix4 ablation_joint_fo_retire ablation_joint_fo_retire_r2 ablation_joint_fo_tap ablation_joint_s1_word ablation_joint_s1_fixed ablation_joint_s1_fold ablation_joint_parallel_h ablation_joint_wide_h ablation_joint_early_r2_mul ablation_joint_enc_deadline ablation_joint_lowpipe ablation_joint_public_r2 ablation_joint_public_support2 ablation_joint_public_support2_trim}}]
if {$argc > 1 || (!$ablation && $variant ni {baseline stream overlap writelocal mulretire handoff handoffretire rmpeak wrapdecode splitcapture bitmaplocal bitmapfast bitmapmask pairfunnel rephase tailcarry rawhigh rephaseretire})} {
    error "Unsupported HQC v5.1 synthesis variant: $variant"
}
set report_root [file join $root reports thesis_v51]
if {[info exists ::env(HQC51_SYNTH_REPORT_ROOT)]} {
    set report_root [file normalize $::env(HQC51_SYNTH_REPORT_ROOT)]
}
set reports [file join $report_root vivado_$output_variant]
set report_variant $variant
set root_grid [expr {$variant in {ablation_decode ablation_joint ablation_joint_split_bram ablation_joint_radix4 ablation_joint_fo_retire ablation_joint_fo_retire_r2 ablation_joint_fo_tap ablation_joint_s1_word ablation_joint_s1_fixed ablation_joint_s1_fold ablation_joint_parallel_h ablation_joint_wide_h ablation_joint_early_r2_mul ablation_joint_enc_deadline ablation_joint_lowpipe ablation_joint_public_r2 ablation_joint_public_support2 ablation_joint_public_support2_trim}}]
if {$ablation} {
    set variant [expr {$variant in {ablation_mul ablation_joint ablation_joint_split_bram ablation_joint_radix4 ablation_joint_fo_retire ablation_joint_fo_retire_r2 ablation_joint_fo_tap ablation_joint_s1_word ablation_joint_s1_fixed ablation_joint_s1_fold ablation_joint_parallel_h ablation_joint_wide_h ablation_joint_early_r2_mul ablation_joint_enc_deadline ablation_joint_lowpipe ablation_joint_public_r2 ablation_joint_public_support2 ablation_joint_public_support2_trim} ? "rephase" : "bitmapfast"}]
}
set requested_variant $variant
if {$variant in {bitmaplocal bitmapfast bitmapmask pairfunnel rephase tailcarry rawhigh rephaseretire}} { set variant splitcapture }
file mkdir $reports
set part xc7a200tfbg484-3
set generics {P=2 OMEGA=67 OMEGA_R=76 OMEGA_E=76 MAX_W=76}
set period 8.0
if {[info exists ::env(HQC51_SYNTH_PERIOD_NS)]} {
    set override $::env(HQC51_SYNTH_PERIOD_NS)
    if {![regexp {^[0-9]+(\.[0-9]+)?$} $override] || $override <= 0} {
        error "HQC51_SYNTH_PERIOD_NS must be a positive period in ns"
    }
    set period $override
}
set defines {}
set manifests {hqc51_baseline_defines.txt kem_qualified_decoder_defines.txt}
if {$variant ne "baseline"} { lappend manifests hqc51_stream_defines.txt }
if {$variant ni {baseline stream}} { lappend manifests hqc51_overlap_defines.txt }
if {$variant in {writelocal handoff handoffretire rmpeak wrapdecode splitcapture}} { lappend manifests hqc51_writelocal_defines.txt }
if {$variant in {mulretire handoffretire}} { lappend manifests hqc51_mulretire_defines.txt }
if {$variant in {handoff handoffretire rmpeak wrapdecode splitcapture}} { lappend manifests hqc51_handoff_defines.txt }
if {$variant eq "rmpeak"} { lappend manifests hqc51_rmpeak_defines.txt }
if {$variant in {wrapdecode splitcapture}} { lappend manifests hqc51_wrapdecode_defines.txt }
if {$variant eq "splitcapture"} { lappend manifests hqc51_splitcapture_defines.txt }
if {$requested_variant in {bitmaplocal bitmapfast bitmapmask pairfunnel rephase tailcarry rawhigh rephaseretire}} { lappend manifests hqc51_bitmaplocal_defines.txt }
if {$requested_variant in {bitmapfast bitmapmask pairfunnel rephase tailcarry rawhigh rephaseretire}} { lappend manifests hqc51_bitmapfast_defines.txt }
if {$requested_variant eq "bitmapmask"} { lappend manifests hqc51_bitmapmask_defines.txt }
if {$requested_variant eq "pairfunnel"} { lappend manifests hqc51_pairfunnel_defines.txt }
if {$requested_variant in {rephase tailcarry rawhigh rephaseretire}} { lappend manifests hqc51_rephase_defines.txt }
if {$requested_variant eq "tailcarry"} { lappend manifests hqc51_tailcarry_defines.txt }
if {$requested_variant eq "rawhigh"} { lappend manifests hqc51_rawhigh_defines.txt }
if {$requested_variant eq "rephaseretire"} { lappend manifests hqc51_mulretire_defines.txt }
foreach name $manifests {
    set input [open [file join $root scripts $name] r]
    lappend defines {*}[split [string trim [read $input]] \n]
    close $input
}
if {$ablation} { lappend defines HQC_DECODE_LOCAL_PREFIX HQC51_EARLY_REJECT_HASH }
if {$root_grid} { lappend defines HQC_DECODE_ROOT_GRID }
if {$report_variant eq "ablation_joint_lowpipe"} { lappend defines HQC_BITMAP_LOW_QUERY_PIPE }
if {$report_variant in {ablation_joint_fo_retire_r2 ablation_joint_fo_tap ablation_joint_s1_word ablation_joint_s1_fixed ablation_joint_s1_fold ablation_joint_parallel_h ablation_joint_wide_h ablation_joint_early_r2_mul ablation_joint_public_r2 ablation_joint_public_support2 ablation_joint_public_support2_trim}} { lappend defines HQC51_PUBLIC_R2 }
if {$report_variant in {ablation_joint_public_support2 ablation_joint_public_support2_trim}} {
    lappend defines HQC51_PUBLIC_SUPPORT2 HQC_SUPPORT2_RETAIN_SLOTS HQC_SUPPORT2_RETAIN_FLAGS
}
if {$report_variant eq "ablation_joint_public_support2_trim"} { lappend defines HQC51_SUPPORT1_SPECIALIZE }
if {$report_variant eq "ablation_joint_split_bram"} { lappend defines HQC_VECTOR_SPLIT_BRAM }
if {$report_variant eq "ablation_joint_radix4"} { lappend defines HQC_MUL_RADIX4_FUNNEL }
if {$report_variant in {ablation_joint_fo_retire ablation_joint_fo_retire_r2 ablation_joint_fo_tap ablation_joint_s1_word ablation_joint_s1_fixed ablation_joint_s1_fold ablation_joint_parallel_h ablation_joint_wide_h ablation_joint_early_r2_mul}} { lappend defines HQC51_FO_RETIRE }
if {$report_variant in {ablation_joint_fo_tap ablation_joint_s1_word ablation_joint_s1_fixed ablation_joint_s1_fold ablation_joint_parallel_h ablation_joint_wide_h ablation_joint_early_r2_mul}} { lappend defines HQC51_R2_CAPTURE_TAP }
if {$report_variant in {ablation_joint_s1_word ablation_joint_s1_fixed ablation_joint_s1_fold ablation_joint_parallel_h ablation_joint_wide_h ablation_joint_early_r2_mul}} { lappend defines HQC51_S1_WORD_ASSEMBLY }
if {$report_variant in {ablation_joint_s1_fixed ablation_joint_s1_fold ablation_joint_parallel_h ablation_joint_wide_h ablation_joint_early_r2_mul}} { lappend defines HQC51_S1_FIXED_SERVICE }
if {$report_variant in {ablation_joint_s1_fold ablation_joint_parallel_h ablation_joint_wide_h ablation_joint_early_r2_mul}} { lappend defines HQC51_S1_FOLD_REDUCE }
if {$report_variant in {ablation_joint_parallel_h ablation_joint_wide_h ablation_joint_early_r2_mul}} { lappend defines HQC51_PARALLEL_H }
if {$report_variant in {ablation_joint_wide_h ablation_joint_early_r2_mul}} { lappend defines HQC51_WIDE_H }
if {$report_variant eq "ablation_joint_early_r2_mul"} { lappend defines HQC51_EARLY_R2_MUL }
if {$pair_h} { lappend defines HQC51_PAIR_H HQC51_OUTPUT_ISOLATION }
if {$direct_word} { lappend defines HQC51_S1_DIRECT_WORD }
if {$early_fold} { lappend defines HQC51_S1_EARLY_FOLD }
if {$query_fold} { lappend defines HQC51_S1_QUERY_FOLD }
if {$direct_x} { lappend defines HQC51_DIRECT_X }
if {$public_release} { lappend defines HQC51_ENCAPS_DEADLINE HQC51_KEM_RELEASE }
if {$s1_lookahead} { lappend defines HQC51_S1_LOOKAHEAD }
if {$commit_overlap} { lappend defines HQC51_S1_COMMIT_OVERLAP }
if {$report_variant eq "ablation_joint_enc_deadline"} { lappend defines HQC51_ENCAPS_DEADLINE HQC51_OUTPUT_ISOLATION }
set rtl {}
if {$shared_join} {
    lappend defines HQC51_JOIN_INTEGRATED
    lappend rtl [file join $root sim hqc51_join_core.sv]
}
set input [open [file join $root sim modelsim_filelist_kem_entropy.f] r]
foreach line [split [read $input] \n] {
    if {![regexp {^\.\./\.\./project_v1/(src/rtl/.+\.sv)$} [string trim $line] _ path]} { continue }
    if {[file tail $path] eq "gf256_mul_rom_pair.sv"} {
        set path src/rtl/core/gf256_mul_decode_bilinear_exp.sv
    }
    lappend rtl [file join $root $path]
}
close $input
if {$root_grid} { lappend rtl [file join $root src rtl codec hqc_wb_recover_root_grid.sv] }
if {$report_variant in {ablation_joint_fo_retire_r2 ablation_joint_fo_tap ablation_joint_s1_word ablation_joint_s1_fixed ablation_joint_s1_fold ablation_joint_parallel_h ablation_joint_wide_h ablation_joint_early_r2_mul ablation_joint_public_r2 ablation_joint_public_support2 ablation_joint_public_support2_trim}} {
    foreach file {hqc_fast_range_const.sv hqc_support2_public_scan.sv} {
        lappend rtl [file join $root src rtl sampler $file]
    }
}
if {$report_variant in {ablation_joint_public_support2 ablation_joint_public_support2_trim}} {
    lappend rtl [file join $root src rtl sampler hqc51_dense_support_public.sv]
}
foreach path {hash/hqc51_seed_expand mem/hqc_bram_sdpram mem/hqc_sdp_clock
              mem/hqc_vec128_sdp_phase mem/hqc_vec128_sdp_bridge} {
    lappend rtl [file join $root src rtl $path.sv]
}
set revision [exec git -C $root rev-parse HEAD]
set dirty [expr {[exec git -C $root status --porcelain --untracked-files=no] ne ""}]
cd [file join $root sim]
read_verilog -sv $rtl
set_property verilog_define $defines [current_fileset]
synth_design -top hqc_kem_top -part $part -mode out_of_context -generic $generics -max_dsp 0
create_clock -name clk -period $period [get_ports clk]
report_utilization -file [file join $reports utilization.rpt]
report_utilization -hierarchical -file [file join $reports hierarchy.rpt]
report_ram_utilization -file [file join $reports ram.rpt]
report_timing_summary -delay_type min_max -file [file join $reports timing.rpt]
set dsps [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]]
set latches [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ LD*}]]
set receipt [open [file join $reports configuration.txt] w]
puts $receipt "REVISION=$revision\nDIRTY=$dirty\nPART=$part\nGENERICS=$generics\nDEFINES=$defines\nVARIANT=$output_variant"
puts $receipt "PERIOD_NS=$period\nDSP_COUNT=$dsps\nLATCH_COUNT=$latches\nSTATE=POST_SYNTH_ONLY_NOT_ROUTED"
close $receipt
if {$dsps || $latches} { error "Synthesized $dsps DSP cells and $latches latches" }
write_checkpoint -force [file join $reports post_synth.dcp]
