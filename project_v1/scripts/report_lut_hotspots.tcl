set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports optimization]
file mkdir $reports

open_project [file join $root project_v1.xpr]
open_run synth_1

report_utilization -hierarchical -hierarchical_depth 8 \
    -file [file join $reports hotspots-hierarchy.rpt]
report_high_fanout_nets -timing -max_nets 100 \
    -file [file join $reports hotspots-fanout.rpt]
report_design_analysis -congestion -file [file join $reports hotspots-congestion.rpt]

close_design
close_project
