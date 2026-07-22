set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports]
file mkdir $reports

read_verilog -sv [file join $root src rtl core gf256_mul.sv]
read_verilog -sv [file join $root src rtl core gf256_inv.sv]
read_verilog -sv [file join $root src rtl codec hqc_rs_fast.sv]
synth_design -top hqc_rs_fast \
    -part xc7a200tfbg484-3 -mode out_of_context \
    -flatten_hierarchy rebuilt -max_dsp 0
# Leaf OOC timing covers internal paths. Full codec integration supplies the
# register-to-register boundary paths; no artificial I/O delays are invented.
create_clock -name clk -period 6.667 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]

set utilization_path [file join $reports task9_rs_fast_utilization.rpt]
report_utilization -hierarchical -file $utilization_path
report_timing_summary -delay_type min_max -max_paths 10 \
    -file [file join $reports task9_rs_fast_post_synth_timing.rpt]

opt_design
place_design -directive ExtraPostPlacementOpt
phys_opt_design -directive AggressiveExplore
route_design -directive AggressiveExplore
set tight_pin_file [file join [pwd] tight_setup_hold_pins.txt]
if {[file exists $tight_pin_file]} {
    file rename -force $tight_pin_file \
        [file join $reports task9_rs_fast_tight_setup_hold_pins.txt]
}
report_timing_summary -delay_type min_max -max_paths 10 \
    -file [file join $reports task9_rs_fast_timing.rpt]
report_route_status -file [file join $reports task9_rs_fast_route_status.rpt]
report_drc -checks {MDRV-1 LUTLP-1} \
    -file [file join $reports task9_rs_fast_drc.rpt]

set fp [open $utilization_path r]
set utilization_text [read $fp]
close $fp
set total_luts ""
set lutrams ""
foreach line [split $utilization_text "\n"] {
    if {[regexp {^\|\s*hqc_rs_fast\s*\|\s*\(top\)\s*\|\s*([0-9]+)\s*\|\s*[0-9]+\s*\|\s*([0-9]+)\s*\|} $line -> total lutram]} {
        set total_luts $total
        set lutrams $lutram
    }
}
if {$total_luts eq ""} { error "Could not parse fast RS hierarchical LUTs" }
if {$total_luts > 8500} { error "Fast RS exceeds Phase A 8500 LUT budget: LUT=$total_luts" }
if {$lutrams > 16} { error "Fast RS uses excessive LUTRAM: LUTRAM=$lutrams" }

set dsp_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]]
set ff_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ FD*}]]
if {$dsp_count != 0} { error "Fast RS uses DSP resources" }

set setup_paths [get_timing_paths -quiet -delay_type max -max_paths 1]
set hold_paths [get_timing_paths -quiet -delay_type min -max_paths 1]
if {[llength $setup_paths] == 0 || [llength $hold_paths] == 0} {
    error "Fast RS timing paths are missing"
}
set wns [get_property SLACK $setup_paths]
set whs [get_property SLACK $hold_paths]
if {$wns < 0.0} { error "Fast RS misses routed 6.667 ns timing: WNS=$wns" }
if {$whs < 0.0} { error "Fast RS has routed hold violation: WHS=$whs" }

set unrouted_count [llength [get_nets -quiet -hierarchical -filter {ROUTE_STATUS == UNROUTED}]]
if {$unrouted_count != 0} { error "Fast RS contains unrouted nets: count=$unrouted_count" }
set blocking_drc [get_drc_violations -quiet]
if {[llength $blocking_drc] != 0} {
    error "Fast RS has multiple-driver or combinational-loop DRC violations"
}

set fp [open [file join $reports task9_rs_fast_gate.txt] w]
puts $fp "TOP=hqc_rs_fast"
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
