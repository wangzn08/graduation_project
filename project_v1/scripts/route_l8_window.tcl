set root [file normalize [file join [file dirname [info script]] ..]]
if {[info exists ::env(HQC_ROUTE_V51_VARIANT)] && $::env(HQC_ROUTE_V51_VARIANT) ne ""} {
    set variant $::env(HQC_ROUTE_V51_VARIANT)
    if {$variant ni {baseline stream overlap writelocal handoff handoffretire rmpeak wrapdecode splitcapture bitmaplocal bitmapfast bitmapmask rephase tailcarry rawhigh rephaseretire ablation_control ablation_mul ablation_decode ablation_joint ablation_joint_lowpipe ablation_joint_public_r2}} { error "Unsupported v5.1 route variant" }
    set reports [file join $root reports thesis_v51 vivado_$variant]
} else {
    set variant $::env(HQC_ROUTE_VARIANT)
    if {![regexp {^window(_[a-z0-9]+)*$} $variant]} { error "Unsupported route variant" }
    set reports [file join $root reports l8_window kem_$variant]
}
set postopt 0
if {[info exists ::env(HQC_ROUTE_FROM)] && $::env(HQC_ROUTE_FROM) ne ""} {
    set from $::env(HQC_ROUTE_FROM)
    if {![regexp {^[a-z0-9_]+$} $from] || ![info exists ::env(HQC_ROUTE_TAG)] ||
        $::env(HQC_ROUTE_TAG) eq "" || $::env(HQC_ROUTE_TAG) eq $from} {
        error "Post-route optimization requires distinct named source and destination routes"
    }
    set source [file join $reports route_$from post_route.dcp]
    set postopt 1
} else {
    set source [file join $reports post_synth.dcp]
}
open_checkpoint $source
set period 6.667
if {[info exists ::env(HQC_ROUTE_PERIOD)]} { set period $::env(HQC_ROUTE_PERIOD) }
create_clock -name clk -period $period [get_ports clk]
if {[info exists ::env(HQC_ROUTE_TAG)] && $::env(HQC_ROUTE_TAG) ne ""} {
    set reports [file join $reports route_$::env(HQC_ROUTE_TAG)]
    file mkdir $reports
}
cd $reports
# OOC reference clock root, not a board pin assignment or chip clock-tree signoff.
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
if {$postopt} {
    phys_opt_design -directive AggressiveExplore
} else {
    opt_design
    place_design -directive Explore
    phys_opt_design -directive Explore
    route_design -directive Explore
}
report_utilization -file [file join $reports utilization_route.rpt]
report_utilization -hierarchical -file [file join $reports hierarchy_route.rpt]
report_timing_summary -delay_type min_max -max_paths 20 -file [file join $reports timing_route.rpt]
report_route_status -file [file join $reports route_status.rpt]
report_drc -file [file join $reports drc_route.rpt]
write_checkpoint -force [file join $reports post_route.dcp]
set fp [open [file join $reports implementation_scope.txt] w]
puts $fp "OOC_INTERNAL_PLACEMENT_AND_ROUTING_ONLY"
puts $fp "CLOCK_PERIOD_NS=$period\nREFERENCE_CLOCK_ROOT=BUFGCTRL_X0Y0"
puts $fp "NO_BOARD_LOC_IOSTANDARD_OR_IO_DELAYS\nNO_BITSTREAM"
close $fp
set path [get_timing_paths -quiet -delay_type max -max_paths 1]
if {[llength $path] != 1} { error "No routed setup timing path" }
set wns [get_property SLACK $path]
set hold_path [get_timing_paths -quiet -delay_type min -max_paths 1]
if {[llength $hold_path] != 1} { error "No routed hold timing path" }
set whs [get_property SLACK $hold_path]
set dsp_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]]
set latch_count [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ LD*}]]
set coverage PASS
set drc_count 0
check_timing -verbose -file [file join $reports check_timing.rpt]
set fp [open [file join $reports check_timing.rpt] r]
set checks [read $fp]
close $fp
foreach check {no_clock constant_clock unconstrained_internal_endpoints multiple_clock generated_clocks loops latch_loops} {
    if {![regexp [format {checking %s \(([0-9]+)\)} $check] $checks -> count] || $count != 0} {
        set coverage FAIL
    }
}
foreach violation [get_drc_violations -quiet] {
    if {[get_property SEVERITY $violation] in {{Critical Warning} Error}} { incr drc_count }
}
set gate [expr {$wns >= 0.0 && $whs >= 0.0 && !$dsp_count && !$latch_count &&
                $coverage eq "PASS" && !$drc_count ? "PASS" : "FAIL"}]
set fp [open [file join $reports route_gate.txt] w]
puts $fp "VARIANT=$variant\nPERIOD_NS=$period\nWNS_NS=$wns\nWHS_NS=$whs\nDSP_COUNT=$dsp_count\nTIMING_GATE=$gate"
puts $fp "LATCH_COUNT=$latch_count\nINTERNAL_TIMING_COVERAGE=$coverage\nDRC_ERROR_CRITICAL_WARNING=$drc_count"
puts $fp "ROUTE_INPUT_BLOB=[string trim [exec git hash-object -- $source]]"
if {$postopt} {
    puts $fp "POSTOPT_INPUT_ROUTE=$from"
    puts $fp "POSTOPT_INPUT_BLOB=[string trim [exec git hash-object -- $source]]"
}
puts $fp "SCOPE=OOC_REFERENCE_CLOCK_NOT_BOARD_SIGNOFF"
close $fp
puts "ROUTED_TIMING_GATE=$gate WNS=$wns"
