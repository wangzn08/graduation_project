set root [file normalize [file join [file dirname [info script]] ..]]
set window_mode $::env(HQC_L8_WINDOW)
set variant [expr {$window_mode ? "window" : "baseline"}]
set range_pipeline 0
if {[info exists ::env(HQC_RANGE_PIPELINE)]} { set range_pipeline $::env(HQC_RANGE_PIPELINE) }
if {$range_pipeline} { set variant [expr {$window_mode ? "window_range" : "range"}] }
set fo_pipeline 0
if {[info exists ::env(HQC_FO_PIPELINE)]} { set fo_pipeline $::env(HQC_FO_PIPELINE) }
if {$fo_pipeline} { append variant _fo }
set shared_funnel 0
if {[info exists ::env(HQC_SHARED_FUNNEL)]} { set shared_funnel $::env(HQC_SHARED_FUNNEL) }
if {$shared_funnel} { append variant _shared }
set rs_const 0
if {[info exists ::env(HQC_RS_CONST)]} { set rs_const $::env(HQC_RS_CONST) }
if {$rs_const} { append variant _rsconst }
set vector_pipeline 0
if {[info exists ::env(HQC_VECTOR_PIPELINE)]} { set vector_pipeline $::env(HQC_VECTOR_PIPELINE) }
if {$vector_pipeline} { append variant _vector }
set sampler_bitmap 0
if {[info exists ::env(HQC_SAMPLER_BITMAP)]} { set sampler_bitmap $::env(HQC_SAMPLER_BITMAP) }
if {$sampler_bitmap} { append variant _bitmap }
set resident_product 0
if {[info exists ::env(HQC_RESIDENT_PRODUCT)]} { set resident_product $::env(HQC_RESIDENT_PRODUCT) }
if {$resident_product} { append variant _resident }
set direct_residual 0
if {[info exists ::env(HQC_DIRECT_RESIDUAL)]} { set direct_residual $::env(HQC_DIRECT_RESIDUAL) }
if {$direct_residual} { append variant _directres }
set pack_results 0
if {[info exists ::env(HQC_PACK_RESULTS)]} { set pack_results $::env(HQC_PACK_RESULTS) }
if {$pack_results} { append variant _packresults }
set sdp_vectors [expr {[info exists ::env(HQC_SDP_VECTORS)] && $::env(HQC_SDP_VECTORS) eq "1"}]
if {$sdp_vectors} { append variant _sdp }
set stream_fo_v [expr {[info exists ::env(HQC_STREAM_FO_V)] && $::env(HQC_STREAM_FO_V) eq "1"}]
if {$stream_fo_v} { append variant _fov }
set residual_queue [expr {[info exists ::env(HQC_RESIDUAL_QUEUE)] && $::env(HQC_RESIDUAL_QUEUE) eq "1"}]
if {$residual_queue} { append variant _rq }
set host_write_pipe [expr {[info exists ::env(HQC_HOST_WRITE_PIPE)] && $::env(HQC_HOST_WRITE_PIPE) eq "1"}]
if {$host_write_pipe} { append variant _hwp }
set dense_support [expr {[info exists ::env(HQC_DENSE_SUPPORT)] && $::env(HQC_DENSE_SUPPORT) eq "1"}]
if {$dense_support} { append variant _ds }
set fold_dense_error [expr {[info exists ::env(HQC_FOLD_DENSE_ERROR)] && $::env(HQC_FOLD_DENSE_ERROR) eq "1"}]
if {$fold_dense_error} { append variant _fde }
set bitmap_lookahead [expr {[info exists ::env(HQC_BITMAP_LOOKAHEAD)] && $::env(HQC_BITMAP_LOOKAHEAD) eq "1"}]
if {$bitmap_lookahead} { append variant _bla }
set dec_h_overlap [expr {[info exists ::env(HQC_DEC_H_OVERLAP)] && $::env(HQC_DEC_H_OVERLAP) eq "1"}]
if {$dec_h_overlap} { append variant _dho }
set bram_accum 0
if {[info exists ::env(HQC_BRAM_ACCUM)]} { set bram_accum $::env(HQC_BRAM_ACCUM) }
if {$bram_accum} { append variant _bramacc }
set hash_mul_overlap 0
if {[info exists ::env(HQC_HASH_MUL_OVERLAP)]} { set hash_mul_overlap $::env(HQC_HASH_MUL_OVERLAP) }
if {$hash_mul_overlap} { append variant _overlap }
set hierarchy_mode rebuilt
if {[info exists ::env(HQC_PRESERVE_HIERARCHY)] && $::env(HQC_PRESERVE_HIERARCHY)} {
    set hierarchy_mode none
    append variant _preserve
}
set synth_options {}
if {[info exists ::env(HQC_AREA_OPTIMIZED)] && $::env(HQC_AREA_OPTIMIZED)} {
    lappend synth_options -directive AreaOptimized_high
    append variant _areaopt
}
if {[info exists ::env(HQC_SYNTH_TAG)] && $::env(HQC_SYNTH_TAG) ne ""} {
    append variant _$::env(HQC_SYNTH_TAG)
}
set reports [file join $root reports l8_window kem_$variant]
file mkdir $reports
set entropy_replay [expr {[info exists ::env(HQC_ENTROPY_REPLAY)] && $::env(HQC_ENTROPY_REPLAY)}]
set qualified_decoder [expr {[info exists ::env(HQC_KEM_QUALIFIED_DECODER)] && $::env(HQC_KEM_QUALIFIED_DECODER)}]
set direct_index [expr {[info exists ::env(HQC_KEM_DIRECT_INDEX)] && $::env(HQC_KEM_DIRECT_INDEX)}]
set single_index_scan [expr {[info exists ::env(HQC_KEM_SINGLE_INDEX_SCAN)] && $::env(HQC_KEM_SINGLE_INDEX_SCAN)}]
set packed_window_xor [expr {[info exists ::env(HQC_PACKED_WINDOW_XOR)] && $::env(HQC_PACKED_WINDOW_XOR)}]
set narrow_funnel [expr {[info exists ::env(HQC_NARROW_FUNNEL)] && $::env(HQC_NARROW_FUNNEL)}]
set binary_funnel [expr {[info exists ::env(HQC_BINARY_FUNNEL)] && $::env(HQC_BINARY_FUNNEL)}]
set fold4_funnel [expr {[info exists ::env(HQC_FOLD4_FUNNEL)] && $::env(HQC_FOLD4_FUNNEL)}]
set packed_window_ram [expr {[info exists ::env(HQC_PACKED_WINDOW_RAM)] && $::env(HQC_PACKED_WINDOW_RAM)}]
set filelist_name [expr {$entropy_replay ? "modelsim_filelist_kem_entropy.f" : "modelsim_filelist_kem_compact.f"}]
set filelist [open [file join $root sim $filelist_name] r]
set source_lines [split [read $filelist] \n]
close $filelist
set filelist_base [file join $root .. clean_rtl sim]
if {$range_pipeline} {
    read_verilog -sv [file join $root src rtl sampler hqc_fast_range_const.sv]
}
foreach line $source_lines {
    set line [string trim $line]
    if {$line eq "" || [string match "*tb_hqc_kem_area.sv" $line]} { continue }
    set path [file normalize [file join $filelist_base $line]]
    if {![string match "$root/src/rtl/*" $path]} {
        error "RTL outside project_v1 in synthesis filelist: $path"
    }
    if {$qualified_decoder && [file tail $path] eq "gf256_mul_rom_pair.sv"} {
        set path [file join $root src rtl core gf256_mul_decode_bilinear_exp.sv]
    }
    read_verilog -sv $path
}
set defines {HQC_VIVADO HQC_CODEC_HYBRID HQC_RANK_BUDGET HQC_DIRECT_RECOVERY}
if {[info exists ::env(HQC_HOST_TAIL_PREDECODE)] && $::env(HQC_HOST_TAIL_PREDECODE)} {
    lappend defines HQC_HOST_TAIL_PREDECODE
}
if {[info exists ::env(HQC_VECTOR_WRITE_ONEHOT)] && $::env(HQC_VECTOR_WRITE_ONEHOT)} {
    if {!$entropy_replay} {error "Vector write one-hot requires EntropyReplay"}
    lappend defines HQC_VECTOR_WRITE_ONEHOT
}
if {$direct_index} {lappend defines HQC_KEM_DIRECT_INDEX}
if {$single_index_scan} {lappend defines HQC_KEM_SINGLE_INDEX_SCAN}
if {[info exists ::env(HQC_KEM_INDEX_COMMIT_PIPE)] && $::env(HQC_KEM_INDEX_COMMIT_PIPE)} {
    if {!$single_index_scan} {error "Index commit pipe requires single-index scan"}
    lappend defines HQC_KEM_INDEX_COMMIT_PIPE
}
if {$packed_window_xor} {lappend defines HQC_PACKED_WINDOW_XOR}
if {$narrow_funnel} {lappend defines HQC_NARROW_FUNNEL}
if {$binary_funnel} {lappend defines HQC_BINARY_FUNNEL}
if {$fold4_funnel} {lappend defines HQC_FOLD4_FUNNEL HQC_WINDOW_RETIRE_FORWARD}
if {$packed_window_ram} {lappend defines HQC_PACKED_WINDOW_RAM}
if {[info exists ::env(HQC_RS_BASIS_FLAT_OPERANDS)] && $::env(HQC_RS_BASIS_FLAT_OPERANDS)} {
    if {!$qualified_decoder} {error "RS basis flat operands require the qualified decoder"}
    lappend defines HQC_RS_BASIS_FLAT_OPERANDS
}
if {$qualified_decoder} {
    set decoder_manifest [open [file join $root scripts kem_qualified_decoder_defines.txt] r]
    lappend defines {*}[split [string trim [read $decoder_manifest]]]
    close $decoder_manifest
}
if {[info exists ::env(HQC_GF_SPLIT_MSB)] && $::env(HQC_GF_SPLIT_MSB)} {
    lappend defines HQC_GF_SPLIT_MSB
}
if {[info exists ::env(HQC_GF_SHARED_NIBBLE)] && $::env(HQC_GF_SHARED_NIBBLE)} {
    lappend defines HQC_GF_SHARED_NIBBLE
}
if {[info exists ::env(HQC_QUOTIENT_FACTORED)] && $::env(HQC_QUOTIENT_FACTORED)} {
    lappend defines HQC_QUOTIENT_FACTORED
}
if {[info exists ::env(HQC_L8_EARLY_GROUP)] && $::env(HQC_L8_EARLY_GROUP)} {
    lappend defines HQC_L8_EARLY_GROUP
}
if {[info exists ::env(HQC_RS_RECOVERY_ROW_DECODE)] && $::env(HQC_RS_RECOVERY_ROW_DECODE)} {
    lappend defines HQC_RS_RECOVERY_ROW_DECODE
}
if {[info exists ::env(HQC_RS_RECOVERY_ANCHOR_PREFETCH)] && $::env(HQC_RS_RECOVERY_ANCHOR_PREFETCH)} {
    lappend defines HQC_RS_RECOVERY_ANCHOR_PREFETCH
}
if {$sdp_vectors} {
    lappend defines HQC_SDP_VECTORS
    foreach name {hqc_bram_sdpram hqc_sdp_clock hqc_vec128_sdp_phase hqc_vec128_sdp_bridge} {
        read_verilog -sv [file join $root src rtl mem $name.sv]
    }
}
if {$window_mode} { lappend defines HQC_L8_WINDOW }
if {$range_pipeline} { lappend defines HQC_RANGE_PIPELINE }
if {[info exists ::env(HQC_RANGE_CSA)] && $::env(HQC_RANGE_CSA)} {
    if {!$range_pipeline} { error "Range CSA requires RangePipeline" }
    lappend defines HQC_RANGE_CSA
}
if {$fo_pipeline} { lappend defines HQC_FO_PIPELINE }
if {$shared_funnel} { lappend defines HQC_SHARED_FUNNEL }
if {$rs_const} { lappend defines HQC_RS_CONST }
if {$vector_pipeline} { lappend defines HQC_VECTOR_PIPELINE }
if {$sampler_bitmap} { lappend defines HQC_SAMPLER_BITMAP }
if {$resident_product} { lappend defines HQC_RESIDENT_PRODUCT }
if {$direct_residual} { lappend defines HQC_DIRECT_RESIDUAL }
if {$pack_results} { lappend defines HQC_PACK_RESULTS }
if {$stream_fo_v} { lappend defines HQC_STREAM_FO_V }
if {$residual_queue} { lappend defines HQC_RESIDUAL_QUEUE }
if {$host_write_pipe} { lappend defines HQC_HOST_WRITE_PIPE }
if {$entropy_replay} { lappend defines HQC_HOST_TAIL_PIPE HQC_VECTOR_TAIL_PIPE HQC_VECTOR_PAGE_LAYOUT HQC_S1_PRIME_RESIDUE }
if {$dense_support} { lappend defines HQC_DENSE_SUPPORT }
if {$fold_dense_error} { lappend defines HQC_FOLD_DENSE_ERROR }
if {$bitmap_lookahead} { lappend defines HQC_BITMAP_LOOKAHEAD }
if {$dec_h_overlap} { lappend defines HQC_DEC_H_OVERLAP }
if {$bram_accum} { lappend defines HQC_BRAM_ACCUM }
if {$hash_mul_overlap} { lappend defines HQC_HASH_MUL_OVERLAP }
set_property verilog_define $defines [current_fileset]
cd [file join $root sim]
synth_design -top hqc_kem_top -generic P=2 -part xc7a200tfbg484-3 \
    -mode out_of_context -flatten_hierarchy $hierarchy_mode -max_dsp 0 {*}$synth_options
set synthesis_period [expr {$sdp_vectors ? 8.0 : 6.667}]
create_clock -name clk -period $synthesis_period [get_ports clk]
report_utilization -file [file join $reports utilization.rpt]
report_utilization -hierarchical -file [file join $reports hierarchy.rpt]
report_ram_utilization -file [file join $reports ram.rpt]
report_timing_summary -delay_type min_max -max_paths 10 -file [file join $reports timing.rpt]
report_drc -file [file join $reports drc.rpt]
set dsps [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]
set latches [get_cells -quiet -hierarchical -filter {REF_NAME =~ LD*}]
if {[llength $dsps] || [llength $latches]} {
    error "DSP/latch gate failed: DSP=[llength $dsps] latch=[llength $latches]"
}
write_checkpoint -force [file join $reports post_synth.dcp]
set fp [open [file join $reports configuration.txt] w]
puts $fp "QUALIFIED_DECODER=$qualified_decoder"
puts $fp "DIRECT_INDEX=$direct_index"
puts $fp "SINGLE_INDEX_SCAN=$single_index_scan"
puts $fp "PACKED_WINDOW_XOR=$packed_window_xor"
puts $fp "NARROW_FUNNEL=$narrow_funnel"
puts $fp "BINARY_FUNNEL=$binary_funnel"
puts $fp "FOLD4_FUNNEL=$fold4_funnel"
puts $fp "PACKED_WINDOW_RAM=$packed_window_ram"
puts $fp "TOP=hqc_kem_top\nP=2\nWINDOW_MODE=$window_mode\nPERIOD_NS=$synthesis_period"
puts $fp "RANGE_PIPELINE=$range_pipeline"
puts $fp "FO_PIPELINE=$fo_pipeline"
puts $fp "SHARED_FUNNEL=$shared_funnel"
puts $fp "RS_CONST=$rs_const"
puts $fp "VECTOR_PIPELINE=$vector_pipeline"
puts $fp "SAMPLER_BITMAP=$sampler_bitmap"
if {$resident_product} { puts $fp "RESIDENT_PRODUCT=1" }
if {$direct_residual} { puts $fp "DIRECT_RESIDUAL=1" }
if {$pack_results} { puts $fp "PACK_RESULTS=1" }
if {$sdp_vectors} { puts $fp "SDP_VECTORS=1" }
if {$stream_fo_v} { puts $fp "STREAM_FO_V=1" }
if {$residual_queue} { puts $fp "RESIDUAL_QUEUE=1" }
if {$host_write_pipe} { puts $fp "HOST_WRITE_PIPE=1" }
if {$dense_support} { puts $fp "DENSE_SUPPORT=1" }
if {$fold_dense_error} { puts $fp "FOLD_DENSE_ERROR=1" }
if {$bitmap_lookahead} { puts $fp "BITMAP_LOOKAHEAD=1" }
if {$dec_h_overlap} { puts $fp "DEC_H_OVERLAP=1" }
puts $fp "BRAM_ACCUM=$bram_accum"
puts $fp "HASH_MUL_OVERLAP=$hash_mul_overlap"
puts $fp "RS_RECOVERY_ROW_DECODE=[expr {"HQC_RS_RECOVERY_ROW_DECODE" in $defines}]"
puts $fp "L8_EARLY_GROUP=[expr {"HQC_L8_EARLY_GROUP" in $defines}]"
puts $fp "RS_QUOTIENT_FACTORED=[expr {"HQC_QUOTIENT_FACTORED" in $defines}]"
puts $fp "ENTROPY_REPLAY=$entropy_replay"
puts $fp "GF_SHARED_NIBBLE=[expr {"HQC_GF_SHARED_NIBBLE" in $defines}]"
puts $fp "GF_SPLIT_MSB=[expr {"HQC_GF_SPLIT_MSB" in $defines}]"
if {$hierarchy_mode ne "rebuilt"} { puts $fp "FLATTEN_HIERARCHY=$hierarchy_mode" }
if {[llength $synth_options]} { puts $fp "SYNTH_DIRECTIVE=[lindex $synth_options 1]" }
puts $fp "DSP_COUNT=[llength $dsps]\nLATCH_COUNT=[llength $latches]"
puts $fp "STATE=POST_SYNTH_ONLY_NOT_ROUTED"
close $fp
