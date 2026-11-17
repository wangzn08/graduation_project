# Apply the same post-route optimization to both fixed four-GF controls.
set root [file normalize [file join [file dirname [info script]] ..]]
set failures {}
set variants {codec_gao_control codec_online_dedicated_ranked}
if {[llength $argv]} {set variants $argv}
foreach variant $variants {
    if {$variant ni {codec_gao_control codec_online_dedicated_ranked codec_online_direct_v2 codec_online_direct_v3}} {error "Unknown codec variant: $variant"}
    set source [file join $root reports $variant post_route.dcp]
    if {![file exists $source]} {error "Missing baseline checkpoint: $source"}
    set out [file join $root reports $variant postopt]
    file mkdir $out
    open_checkpoint $source
    phys_opt_design -directive AggressiveExplore
    report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
    report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
    report_route_status -file [file join $out route_status.rpt]
    report_drc -checks {MDRV-1 LUTLP-1} -file [file join $out drc_route.rpt]
    set setup [get_property SLACK [get_timing_paths -quiet -delay_type max -max_paths 1]]
    set hold [get_property SLACK [get_timing_paths -quiet -delay_type min -max_paths 1]]
    set violations [llength [get_drc_violations -quiet]]
    set dsps [llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48*}]]
    set latches [llength [get_cells -quiet -hier -filter {REF_NAME =~ LD*}]]
    set identity [string trim [exec git hash-object -- $source]]
    set fp [open [file join $out metrics.json] w]
    set setup_json [expr {$setup eq "" ? "null" : $setup}]
    set hold_json [expr {$hold eq "" ? "null" : $hold}]
    puts $fp [format {{"variant":"%s","part":"%s","period_ns":%s,"wns_ns":%s,"whs_ns":%s,"drc_violations":%d,"dsp_primitives":%d,"latch_primitives":%d,"source_checkpoint_blob":"%s"}} $variant [get_property PART [current_project]] [get_property PERIOD [get_clocks clk]] $setup_json $hold_json $violations $dsps $latches $identity]
    close $fp
    if {$setup eq "" || $hold eq "" || $setup<0 || $hold<0} {lappend failures "$variant timing"}
    if {[llength [get_drc_violations -quiet]]} {lappend failures "$variant DRC"}
    if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {lappend failures "$variant DSP/latch"}
    write_checkpoint -force [file join $out post_route.dcp]
    close_project
}
if {[llength $failures]} {error "Codec comparison gates failed: $failures"}
