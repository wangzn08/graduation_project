set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports]
file mkdir $reports

set synth_only 0
if {[info exists ::env(HQC_SYNTH_ONLY)] && $::env(HQC_SYNTH_ONLY) eq "1"} {
    set synth_only 1
}

open_project [file join $root project_v1.xpr]
set_property verilog_define {HQC_VIVADO} [get_filesets sources_1]
set_property AUTO_INCREMENTAL_CHECKPOINT 0 [get_runs synth_1]
set_property INCREMENTAL_CHECKPOINT "" [get_runs synth_1]
reset_run synth_1
launch_runs synth_1 -jobs 4
wait_on_run synth_1
if {[get_property PROGRESS [get_runs synth_1]] ne "100%"} {
    error "synth_1 did not complete"
}

open_run synth_1
report_utilization -file [file join $reports post_synth_utilization.rpt]
report_utilization -hierarchical -hierarchical_depth 6 -file [file join $reports post_synth_hierarchy.rpt]
report_timing_summary -delay_type max -max_paths 20 -report_unconstrained -file [file join $reports post_synth_timing.rpt]
check_timing -verbose -file [file join $reports post_synth_check_timing.rpt]
report_drc -file [file join $reports post_synth_drc.rpt]
if {[llength [info commands report_ram_utilization]] > 0} {
    report_ram_utilization -file [file join $reports post_synth_ram.rpt]
}

set dsp_cells [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]
set ram36 [get_cells -quiet -hierarchical -filter {REF_NAME =~ RAMB36*}]
set ram18 [get_cells -quiet -hierarchical -filter {REF_NAME =~ RAMB18*}]
set bram_cells [concat $ram36 $ram18]
set tiles [expr {[llength $ram36] + 0.5 * [llength $ram18]}]
set fp [open [file join $reports resource_gate.txt] w]
puts $fp "DSP48_COUNT=[llength $dsp_cells]"
puts $fp "RAMB36_COUNT=[llength $ram36]"
puts $fp "RAMB18_COUNT=[llength $ram18]"
puts $fp "BRAM_TILES=$tiles"
puts $fp "BRAM_PRIMITIVE_COUNT=[llength $bram_cells]"
foreach cell $bram_cells {
    puts $fp "BRAM_CELL=$cell REF_NAME=[get_property REF_NAME $cell]"
}
close $fp
if {[llength $dsp_cells] != 0} { error "DSP48 primitives found after synthesis" }

if {$synth_only} {
    puts "HQC_SYNTH_ONLY=1: stopping after post-synthesis reports"
    close_design
    close_project
    exit 0
}

close_design
reset_run impl_1
launch_runs impl_1 -to_step route_design -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {
    error "impl_1 did not complete"
}

open_run impl_1
report_utilization -file [file join $reports post_route_utilization.rpt]
report_timing_summary -delay_type max -max_paths 20 -report_unconstrained -file [file join $reports post_route_timing.rpt]
check_timing -verbose -file [file join $reports post_route_check_timing.rpt]
report_drc -file [file join $reports post_route_drc.rpt]

set failing [get_timing_paths -quiet -delay_type max -slack_lesser_than 0.0 -max_paths 1]
set worst [get_timing_paths -quiet -delay_type max -max_paths 1]
set fp [open [file join $reports timing_gate.txt] w]
if {[llength $worst] > 0} {
    puts $fp "WNS=[get_property SLACK [lindex $worst 0]]"
    puts $fp "CLOCK_PERIOD_NS=[get_property PERIOD [get_clocks clk]]"
} else {
    puts $fp "WNS=NO_CONSTRAINED_PATH"
}
puts $fp "FAILING_SETUP_PATHS=[llength $failing]"
close $fp
if {[llength $worst] == 0} { error "No constrained timing paths found" }
if {[llength $failing] != 0} { error "Post-route setup timing failed" }
close_project
