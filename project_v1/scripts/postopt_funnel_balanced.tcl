set root [file normalize [file join [file dirname [info script]] ..]]
set source [file join $root reports funnel_fold2_piped post_route.dcp]
set out [file join $root reports funnel_fold2_balanced]
file mkdir $out
open_checkpoint $source
set mmcm [get_cells -hier -filter {REF_NAME == MMCME2_ADV}]
if {[llength $mmcm]!=1} {error "Need one funnel MMCM"}
set old [get_property CLKOUT0_PHASE $mmcm]
set_property CLKOUT0_PHASE 270.0 $mmcm
set_property CLKOUT1_PHASE 45.0 $mmcm
report_clocks -file [file join $out clocks_before_physopt.rpt]
set quad [get_clocks quad_raw]
if {[llength $quad]!=1 || abs([get_property PERIOD $quad]-2.0)>0.0001 ||
    abs([lindex [get_property WAVEFORM $quad] 0]-1.5)>0.0001} {
    error "Changed MMCM phase did not produce the expected real 4x clock"
}
set ret [get_clocks return_raw]
if {[llength $ret]!=1 || abs([lindex [get_property WAVEFORM $ret] 0]-1.0)>0.0001} {error "Balanced return phase mismatch"}
phys_opt_design -directive AggressiveExplore
report_utilization -file [file join $out utilization_route.rpt]
report_timing_summary -delay_type min_max -max_paths 10 -file [file join $out timing_route.rpt]
report_clocks -file [file join $out clocks.rpt]
report_clock_interaction -file [file join $out clock_interaction.rpt]
check_timing -verbose -file [file join $out check_timing.rpt]
report_drc -file [file join $out drc.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set f [open [file join $out check_timing.rpt] r]
set checks [read $f]
close $f
foreach category {no_clock constant_clock unconstrained_internal_endpoints multiple_clock generated_clocks loops latch_loops} {
    if {![regexp [format {checking %s \(([0-9]+)\)} $category] $checks -> count] || $count!=0} {error "Internal coverage failed: $category"}
}
foreach violation [get_drc_violations -quiet] {
    if {[get_property SEVERITY $violation] in {{Critical Warning} Error}} {error "Internal DRC failed: $violation"}
}
set setup [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]
set hold [get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]
set dsp [llength [get_cells -hier -quiet -filter {REF_NAME =~ DSP48*}]]
set latches [llength [get_cells -hier -quiet -filter {REF_NAME =~ LD*}]]
set f [open [file join $out gate.txt] w]
puts $f "PERIOD_NS=8.000\nCLKOUT0_PHASE=270.000\nCLKOUT1_PHASE=45.000\nWNS_NS=$setup\nWHS_NS=$hold\nDSP=$dsp\nLATCH=$latches"
puts $f "TIMING_GATE=[expr {$setup>=0 && $hold>=0 && !$dsp && !$latches ? {PASS}:{FAIL}}]"
puts $f "INTERNAL_TIMING_COVERAGE=PASS\nDRC_ERROR_CRITICAL_WARNING=0"
puts $f "SCOPE=ISOLATED_FUNNEL_POST_ROUTE_PHASE_CHANGE_NOT_WHOLE_KEM_NOT_BOARD_IO"
close $f
set f [open [file join $out identity.txt] w]
puts $f "FLOW=MMCM_PARAMETER_UPDATE_AND_POSTROUTE_PHYSOPT\nORIGINAL_PHASE=$old\nNEW_PHASE=270.000\nNEW_RETURN_PHASE=45.000"
puts $f "INPUT_DCP_GIT_BLOB=[string trim [exec git hash-object -- $source]]"
puts $f "ENGINE_GIT_BLOB=[string trim [exec git hash-object -- [file join $root src rtl core hqc_funnel8_fold2_piped.sv]]]"
puts $f "CLOCK_GIT_BLOB=[string trim [exec git hash-object -- [file join $root src rtl mem hqc_funnel_clock_balanced.sv]]]"
close $f
if {$setup<0 || $hold<0 || $dsp || $latches} {error "Phase270 feasibility gate failed"}
