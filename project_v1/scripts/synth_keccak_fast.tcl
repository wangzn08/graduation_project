set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports]
file mkdir $reports

set top hqc_keccak_f1600_fast
if {$argc >= 1} {
    set top [lindex $argv 0]
}
if {$top ni {hqc_keccak_f1600_fast hqc_sponge_fast}} {
    error "Unsupported fast hash synthesis top: $top"
}

if {$top eq "hqc_sponge_fast"} {
    read_verilog -sv [file join $root src rtl common hqc_kem_pkg.sv]
}
read_verilog -sv [file join $root src rtl hash hqc_keccak_round.sv]
if {$top eq "hqc_sponge_fast"} {
    read_verilog -sv [file join $root src rtl hash hqc_sponge_fast.sv]
    set report_stem task4_sponge_fast
} else {
    read_verilog -sv [file join $root src rtl hash hqc_keccak_f1600_fast.sv]
    set report_stem task3_keccak_fast
}
synth_design -top $top \
    -part xc7a200tfbg484-3 -mode out_of_context \
    -flatten_hierarchy rebuilt -max_dsp 0
create_clock -name clk -period 6.667 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]

set utilization_path [file join $reports ${report_stem}_utilization.rpt]
set timing_path [file join $reports ${report_stem}_timing.rpt]
report_utilization -hierarchical -file $utilization_path
report_timing_summary -delay_type min_max -max_paths 10 -file $timing_path

set fp [open $utilization_path r]
set utilization_text [read $fp]
close $fp
set total_luts ""
foreach line [split $utilization_text "\n"] {
    if {[regexp "^\\|\\s*$top\\s*\\|\\s*\\(top\\)\\s*\\|\\s*([0-9]+)\\s*\\|" $line -> value]} {
        set total_luts $value
    }
}
if {$total_luts eq ""} {
    error "Could not parse Keccak hierarchical Total LUTs"
}

set dsp_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]]
set ff_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ FD*}]]
if {$dsp_count != 0} { error "Fast Keccak uses DSP resources" }

set setup_paths [get_timing_paths -quiet -delay_type max -max_paths 1]
if {[llength $setup_paths] == 0} { error "No setup timing path found" }
set wns [get_property SLACK $setup_paths]
if {$wns < 0.0} { error "$top misses 6.667 ns post-synth timing: WNS=$wns" }
if {$top eq "hqc_sponge_fast" && $total_luts > 5500} {
    error "Fast Sponge exceeds 5500 LUT budget: LUT=$total_luts"
}

set fp [open [file join $reports ${report_stem}_gate.txt] w]
puts $fp "TOP=$top"
puts $fp "PERMUTATION_CYCLES=24"
puts $fp "VIVADO_HIER_TOTAL_LUTS=$total_luts"
puts $fp "RAW_FF_PRIMITIVE_COUNT=$ff_count"
puts $fp "DSP48_COUNT=$dsp_count"
puts $fp "POST_SYNTH_WNS_NS=$wns"
puts $fp "CLOCK_PERIOD_NS=6.667"
close $fp
