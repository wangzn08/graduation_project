set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports]
file mkdir $reports

read_verilog -sv [file join $root src rtl common hqc_kem_pkg.sv]
read_verilog -sv [file join $root src rtl sampler hqc_sampler_fast.sv]
synth_design -top hqc_sampler_fast \
    -part xc7a200tfbg484-3 -mode out_of_context \
    -flatten_hierarchy rebuilt -max_dsp 0
create_clock -name clk -period 6.667 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]

set utilization_path [file join $reports task5_sampler_fast_utilization.rpt]
report_utilization -hierarchical -file $utilization_path
report_ram_utilization -file [file join $reports task5_sampler_fast_ram.rpt]
report_timing_summary -delay_type min_max -max_paths 10 \
    -file [file join $reports task5_sampler_fast_post_synth_timing.rpt]

opt_design
place_design
phys_opt_design
route_design
set tight_pin_file [file join [pwd] tight_setup_hold_pins.txt]
if {[file exists $tight_pin_file]} {
    file rename -force $tight_pin_file \
        [file join $reports task5_sampler_fast_tight_setup_hold_pins.txt]
}
report_timing_summary -delay_type min_max -max_paths 10 \
    -file [file join $reports task5_sampler_fast_timing.rpt]

set fp [open $utilization_path r]
set utilization_text [read $fp]
close $fp
set total_luts ""
set lutrams ""
foreach line [split $utilization_text "\n"] {
    if {[regexp {^\|\s*hqc_sampler_fast\s*\|\s*\(top\)\s*\|\s*([0-9]+)\s*\|\s*[0-9]+\s*\|\s*([0-9]+)\s*\|} $line -> total lutram]} {
        set total_luts $total
        set lutrams $lutram
    }
}
if {$total_luts eq ""} { error "Could not parse Sampler hierarchical LUTs" }
if {$total_luts > 2000} { error "Fast Sampler exceeds 2000 LUT budget: LUT=$total_luts" }

set dsp_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]]
set ff_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ FD*}]]
set ramb18_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME == RAMB18E1}]]
set ramb36_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME == RAMB36E1}]]
if {$dsp_count != 0} { error "Fast Sampler uses DSP resources" }
if {$ramb18_count > 14 || $ramb36_count != 0} {
    error "Fast Sampler exceeds fourteen shared RAMB18 replicas: RAMB18=$ramb18_count RAMB36=$ramb36_count"
}

set setup_paths [get_timing_paths -quiet -delay_type max -max_paths 1]
if {[llength $setup_paths] == 0} { error "No setup timing path found" }
set wns [get_property SLACK $setup_paths]
if {$wns < 0.0} { error "Fast Sampler misses routed 6.667 ns timing: WNS=$wns" }

set fp [open [file join $reports task5_sampler_fast_gate.txt] w]
puts $fp "TOP=hqc_sampler_fast"
puts $fp "VIVADO_HIER_TOTAL_LUTS=$total_luts"
puts $fp "VIVADO_HIER_LUTRAMS=$lutrams"
puts $fp "RAW_FF_PRIMITIVE_COUNT=$ff_count"
puts $fp "RAMB18E1_COUNT=$ramb18_count"
puts $fp "RAMB36E1_COUNT=$ramb36_count"
puts $fp "DSP48_COUNT=$dsp_count"
puts $fp "POST_ROUTE_WNS_NS=$wns"
puts $fp "CLOCK_PERIOD_NS=6.667"
close $fp
