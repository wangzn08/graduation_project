set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports]
file mkdir $reports
set_property verilog_define {HQC_VIVADO} [current_fileset]

read_verilog -sv [file join $root src rtl core gf256_mul.sv]
read_verilog -sv [file join $root src rtl core gf256_inv.sv]
read_verilog -sv [file join $root src rtl codec hqc_rs_fast.sv]
read_verilog -sv [file join $root src rtl mem hqc_rs_coeff_rf.sv]
read_verilog -sv [file join $root src rtl codec hqc_rs_bram.sv]
read_verilog -sv [file join $root src rtl codec hqc_rm_fast.sv]
read_verilog -sv [file join $root src rtl codec hqc_codec_fast.sv]
synth_design -top hqc_codec_fast \
    -part xc7a200tfbg484-3 -mode out_of_context \
    -flatten_hierarchy rebuilt -max_dsp 0
create_clock -name clk -period 6.667 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]

set utilization_path [file join $reports task9_codec_fast_utilization.rpt]
report_utilization -hierarchical -file $utilization_path
report_timing_summary -delay_type min_max -max_paths 10 \
    -file [file join $reports task9_codec_fast_post_synth_timing.rpt]

opt_design
place_design -directive ExtraPostPlacementOpt
phys_opt_design -directive AggressiveExplore
route_design -directive AggressiveExplore
set tight_pin_file [file join [pwd] tight_setup_hold_pins.txt]
if {[file exists $tight_pin_file]} {
    file rename -force $tight_pin_file \
        [file join $reports task9_codec_fast_tight_setup_hold_pins.txt]
}
report_timing_summary -delay_type min_max -max_paths 10 \
    -file [file join $reports task9_codec_fast_timing.rpt]
report_route_status -file [file join $reports task9_codec_fast_route_status.rpt]
report_drc -checks {MDRV-1 LUTLP-1} \
    -file [file join $reports task9_codec_fast_drc.rpt]

set fp [open $utilization_path r]
set utilization_text [read $fp]
close $fp
set total_luts ""
set lutrams ""
foreach line [split $utilization_text "\n"] {
    if {[regexp {^\|\s*hqc_codec_fast\s*\|\s*\(top\)\s*\|\s*([0-9]+)\s*\|\s*[0-9]+\s*\|\s*([0-9]+)\s*\|} $line -> total lutram]} {
        set total_luts $total
        set lutrams $lutram
    }
}
if {$total_luts eq ""} { error "Could not parse fast codec hierarchical LUTs" }
# Phase A is performance-first. The final area pass will fold the parallel GF
# lanes after the 128-bit production integration is functionally closed.
if {$total_luts > 12500} { error "Fast codec exceeds Phase A 12500 LUT budget: LUT=$total_luts" }
if {$lutrams > 16} { error "Fast codec uses excessive LUTRAM: LUTRAM=$lutrams" }

set dsp_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]]
set ff_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ FD*}]]
if {$dsp_count != 0} { error "Fast codec uses DSP resources" }

set setup_paths [get_timing_paths -quiet -delay_type max -max_paths 1]
set hold_paths [get_timing_paths -quiet -delay_type min -max_paths 1]
if {[llength $setup_paths] == 0 || [llength $hold_paths] == 0} {
    error "Fast codec timing paths are missing"
}
set wns [get_property SLACK $setup_paths]
set whs [get_property SLACK $hold_paths]
if {$wns < 0.0} { error "Fast codec misses routed 6.667 ns timing: WNS=$wns" }
if {$whs < 0.0} { error "Fast codec has routed hold violation: WHS=$whs" }

set unrouted_count [llength [get_nets -quiet -hierarchical -filter {ROUTE_STATUS == UNROUTED}]]
if {$unrouted_count != 0} { error "Fast codec contains unrouted nets: count=$unrouted_count" }
set blocking_drc [get_drc_violations -quiet]
if {[llength $blocking_drc] != 0} {
    error "Fast codec has multiple-driver or combinational-loop DRC violations"
}

set fp [open [file join $reports task9_codec_fast_gate.txt] w]
puts $fp "TOP=hqc_codec_fast"
puts $fp "VIVADO_HIER_TOTAL_LUTS=$total_luts"
puts $fp "VIVADO_HIER_LUTRAMS=$lutrams"
puts $fp "RAW_FF_PRIMITIVE_COUNT=$ff_count"
puts $fp "DSP48_COUNT=$dsp_count"
puts $fp "POST_ROUTE_WNS_NS=$wns"
puts $fp "POST_ROUTE_WHS_NS=$whs"
puts $fp "UNROUTED_NET_COUNT=$unrouted_count"
puts $fp "BLOCKING_DRC_COUNT=[llength $blocking_drc]"
puts $fp "CLOCK_PERIOD_NS=6.667"
close $fp
