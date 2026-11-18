set root [file normalize [file join [file dirname [info script]] ..]]
set suffix [lindex $argv 0]
if {![regexp {^[a-z0-9_]+$} $suffix]} {error "Invalid candidate suffix"}
set dirs [glob -directory [file join $root reports l8_window] -types d *_$suffix]
if {[llength $dirs]!=1} {error "Ambiguous candidate"}
set source [file join [lindex $dirs 0] route_area22 post_route.dcp]
set out [file join [lindex $dirs 0] route_area22 postopt]
file mkdir $out
open_checkpoint $source
phys_opt_design -directive AggressiveExplore
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
report_utilization -file [file join $out utilization_route.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
report_route_status -file [file join $out route_status.rpt]
report_drc -checks {MDRV-1 LUTLP-1} -file [file join $out drc_route.rpt]
check_timing -verbose -file [file join $out check_timing.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set setup [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]
set hold [get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]
set f [open [file join $out physical_identity.txt] w]
puts $f "INPUT_BLOB=[string trim [exec git hash-object -- $source]]"
puts $f "OUTPUT_BLOB=[string trim [exec git hash-object -- [file join $out post_route.dcp]]]"
puts $f "SCRIPT_BLOB=[string trim [exec git hash-object -- [info script]]]"
puts $f "WNS_NS=$setup\nWHS_NS=$hold"
close $f
if {$setup<0 || $hold<0} {error "Whole-KEM timing gate failed: setup=$setup hold=$hold"}
if {[llength [get_cells -hier -quiet -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {error "DSP/latch gate failed"}
if {[llength [get_drc_violations -quiet]]} {error "Selected DRC gate failed"}
