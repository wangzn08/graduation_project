set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports]
file mkdir $reports

proc append_report_identity {path report_id selected_top stage achieved_hz} {
    set fp [open $path a]
    puts $fp "ACHIEVED_CLOCK_HZ=$achieved_hz"
    puts $fp "HQC_REPORT_ID=$report_id"
    puts $fp "HQC_TOP=$selected_top"
    puts $fp "HQC_STAGE=$stage"
    close $fp
}

proc write_report_identity {reports report_id selected_top stage} {
    set fp [open [file join $reports paper_beating_report_identity.txt] w]
    puts $fp "REPORT_ID=$report_id"
    puts $fp "TOP=$selected_top"
    puts $fp "COMPLETED_STAGE=$stage"
    close $fp
}

proc write_resource_gate {reports report_id selected_top stage} {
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
    puts $fp "HQC_REPORT_ID=$report_id"
    puts $fp "HQC_TOP=$selected_top"
    puts $fp "HQC_STAGE=$stage"
    foreach cell $bram_cells {
        puts $fp "BRAM_CELL=$cell REF_NAME=[get_property REF_NAME $cell]"
    }
    close $fp
    if {[llength $dsp_cells] != 0} { error "DSP48 primitives found after synthesis" }
}

set synth_only 0
if {[info exists ::env(HQC_SYNTH_ONLY)] && $::env(HQC_SYNTH_ONLY) eq "1"} {
    set synth_only 1
}
set recover_only 0
if {[info exists ::env(HQC_RECOVER_ONLY)] && $::env(HQC_RECOVER_ONLY) eq "1"} {
    set recover_only 1
}

open_project [file join $root project_v1.xpr]
set selected_top [get_property top [get_filesets sources_1]]
set report_id "[clock seconds]_[lindex [pid] 0]"
if {$recover_only} {
    foreach run_name {synth_1 impl_1} {
        set recovery_run [get_runs $run_name]
        if {[get_property PROGRESS $recovery_run] ne "100%" ||
            [get_property NEEDS_REFRESH $recovery_run]} {
            error "$run_name is incomplete or stale; run a full implementation before -RecoverOnly"
        }
    }
}
set stale_patterns {post_route_*.rpt post_route_recovered.dcp implementation_strategy.txt resource_gate.txt timing_gate.txt paper_beating_report_identity.txt paper_beating_gate.txt}
if {!$recover_only} {
    set stale_patterns [concat {post_synth_*.rpt} $stale_patterns]
}
foreach pattern $stale_patterns {
    foreach stale [glob -nocomplain -directory $reports $pattern] { file delete -force $stale }
}
set_property verilog_define {HQC_VIVADO} [get_filesets sources_1]
if {!$recover_only} {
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
    set achieved_hz [expr {1.0e9 / [get_property PERIOD [get_clocks clk]]}]
    append_report_identity [file join $reports post_synth_utilization.rpt] $report_id $selected_top synth $achieved_hz
    append_report_identity [file join $reports post_synth_timing.rpt] $report_id $selected_top synth $achieved_hz
    write_resource_gate $reports $report_id $selected_top synth

    if {$synth_only} {
        write_report_identity $reports $report_id $selected_top synth
        puts "HQC_SYNTH_ONLY=1: stopping after post-synthesis reports"
        close_design
        close_project
        exit 0
    }
    close_design
}

set impl_run [get_runs impl_1]
set expected_strategy Performance_ExplorePostRoutePhysOpt
if {[get_property STRATEGY $impl_run] ne $expected_strategy} {
    error "impl_1 strategy is not $expected_strategy"
}
if {![get_property STEPS.POST_ROUTE_PHYS_OPT_DESIGN.IS_ENABLED $impl_run]} {
    error "post-route physical optimization is not enabled"
}
set strategy_fp [open [file join $reports implementation_strategy.txt] w]
puts $strategy_fp "STRATEGY=[get_property STRATEGY $impl_run]"
puts $strategy_fp "ROUTE_DIRECTIVE=[get_property STEPS.ROUTE_DESIGN.ARGS.DIRECTIVE $impl_run]"
puts $strategy_fp "ROUTE_MORE_OPTIONS=[get_property {STEPS.ROUTE_DESIGN.ARGS.MORE OPTIONS} $impl_run]"
puts $strategy_fp "POST_ROUTE_PHYS_OPT_ENABLED=[get_property STEPS.POST_ROUTE_PHYS_OPT_DESIGN.IS_ENABLED $impl_run]"
puts $strategy_fp "POST_ROUTE_PHYS_OPT_DIRECTIVE=[get_property STEPS.POST_ROUTE_PHYS_OPT_DESIGN.ARGS.DIRECTIVE $impl_run]"
puts $strategy_fp "HQC_REPORT_ID=$report_id"
puts $strategy_fp "HQC_TOP=$selected_top"
close $strategy_fp
if {!$recover_only} {
    reset_run impl_1
    launch_runs impl_1 -to_step {phys_opt_design (Post-Route)} -jobs 4
    wait_on_run impl_1
    if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {
        error "impl_1 did not complete"
    }
}

open_run impl_1
set achieved_hz [expr {1.0e9 / [get_property PERIOD [get_clocks clk]]}]
set recovery_setup [get_timing_paths -quiet -delay_type max -max_paths 1]
if {[llength $recovery_setup] > 0 &&
    [get_property SLACK [lindex $recovery_setup 0]] < 0.0} {
    puts "Post-route WNS is negative; applying AggressiveExplore recovery"
    phys_opt_design -directive AggressiveExplore
    write_checkpoint -force [file join $reports post_route_recovered.dcp]
    set strategy_fp [open [file join $reports implementation_strategy.txt] a]
    puts $strategy_fp "POST_ROUTE_RECOVERY_DIRECTIVE=AggressiveExplore"
    close $strategy_fp
}
report_utilization -file [file join $reports post_route_physopt_utilization.rpt]
report_timing_summary -delay_type min_max -max_paths 20 -report_unconstrained -file [file join $reports post_route_physopt_timing.rpt]
check_timing -verbose -file [file join $reports post_route_physopt_check_timing.rpt]
report_drc -file [file join $reports post_route_physopt_drc.rpt]
append_report_identity [file join $reports post_route_physopt_utilization.rpt] $report_id $selected_top route_physopt $achieved_hz
append_report_identity [file join $reports post_route_physopt_timing.rpt] $report_id $selected_top route_physopt $achieved_hz
write_resource_gate $reports $report_id $selected_top route_physopt
write_report_identity $reports $report_id $selected_top route_physopt

set failing_setup [get_timing_paths -quiet -delay_type max -slack_lesser_than 0.0 -max_paths 1]
set failing_hold [get_timing_paths -quiet -delay_type min -slack_lesser_than 0.0 -max_paths 1]
set worst_setup [get_timing_paths -quiet -delay_type max -max_paths 1]
set worst_hold [get_timing_paths -quiet -delay_type min -max_paths 1]
set fp [open [file join $reports timing_gate.txt] w]
if {[llength $worst_setup] > 0} {
    puts $fp "WNS=[get_property SLACK [lindex $worst_setup 0]]"
    puts $fp "CLOCK_PERIOD_NS=[get_property PERIOD [get_clocks clk]]"
} else {
    puts $fp "WNS=NO_CONSTRAINED_PATH"
}
if {[llength $worst_hold] > 0} {
    puts $fp "WHS=[get_property SLACK [lindex $worst_hold 0]]"
} else {
    puts $fp "WHS=NO_CONSTRAINED_PATH"
}
puts $fp "FAILING_SETUP_PATHS=[llength $failing_setup]"
puts $fp "FAILING_HOLD_PATHS=[llength $failing_hold]"
close $fp
if {[llength $worst_setup] == 0 || [llength $worst_hold] == 0} {
    error "No constrained setup or hold timing paths found"
}
if {[llength $failing_setup] != 0} { error "Post-route setup timing failed" }
if {[llength $failing_hold] != 0} { error "Post-route hold timing failed" }

set allowed_drc_rules {CFGBVS-1 CHECK-3 REQP-1839 REQP-1840 RTSTAT-10}
set blocking_drc {}
set unexpected_drc_warnings {}
foreach violation [get_drc_violations -quiet] {
    set severity [get_property SEVERITY $violation]
    set rule [lindex [split [get_property NAME $violation] #] 0]
    if {$severity eq "Error" || $severity eq "Critical Warning"} {
        lappend blocking_drc [get_property NAME $violation]
    } elseif {$severity eq "Warning" &&
              [lsearch -exact $allowed_drc_rules $rule] < 0} {
        lappend unexpected_drc_warnings [get_property NAME $violation]
    }
}
set drc_fp [open [file join $reports drc_gate.txt] w]
puts $drc_fp "ALLOWED_WARNING_RULES=[join $allowed_drc_rules ,]"
puts $drc_fp "BLOCKING_DRC_COUNT=[llength $blocking_drc]"
puts $drc_fp "UNEXPECTED_DRC_WARNING_COUNT=[llength $unexpected_drc_warnings]"
puts $drc_fp "BLOCKING_DRC=[join $blocking_drc ,]"
puts $drc_fp "UNEXPECTED_DRC_WARNINGS=[join $unexpected_drc_warnings ,]"
close $drc_fp
if {[llength $blocking_drc] != 0} { error "Blocking DRC violations found" }
if {[llength $unexpected_drc_warnings] != 0} {
    error "Unexpected DRC warnings found"
}
close_project
