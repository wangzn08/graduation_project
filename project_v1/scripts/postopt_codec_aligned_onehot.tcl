# Keep timing repair separate from the reproducible default-route candidate.
set root [file normalize [file join [file dirname [info script]] ..]]
set variant codec_aligned_onehot_v1
set input [file join $root reports $variant post_route.dcp]
set out [file join $root reports $variant postopt]
file mkdir $out
open_checkpoint $input
phys_opt_design -directive AggressiveExplore
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
report_ram_utilization -file [file join $out ram_route.rpt]
report_timing_summary -delay_type min_max -file [file join $out timing_route.rpt]
report_route_status -file [file join $out route_status.rpt]
report_drc -checks {MDRV-1 LUTLP-1} -file [file join $out drc_route.rpt]
report_timing -delay_type max -max_paths 20 -file [file join $out critical_setup.rpt]
write_checkpoint -force [file join $out post_route.dcp]
set fp [open [file join $out input_identity.txt] w]
puts $fp "SOURCE_CHECKPOINT_BLOB=[string trim [exec git hash-object -- $input]]"
puts $fp "POSTOPT_SCRIPT_BLOB=[string trim [exec git hash-object -- [info script]]]"
close $fp
set setup [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]
set hold [get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]
if {$setup < 0 || $hold < 0} {error "Aligned post-route timing gate failed: setup=$setup hold=$hold"}
if {[llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48* || REF_NAME =~ LD*}]]} {error "DSP/latch gate failed"}
if {[llength [get_drc_violations -quiet]]} {error "Selected DRC gate failed"}
