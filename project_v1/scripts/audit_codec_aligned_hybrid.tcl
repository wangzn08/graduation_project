set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports codec_aligned_hybrid_v1]
if {[llength $argv]} {
    if {$argv ne "postopt"} {error "Expected optional postopt argument"}
    set out [file join $out postopt]
}
set checkpoint [file join $out post_route.dcp]
open_checkpoint $checkpoint
set wns [get_property SLACK [get_timing_paths -quiet -delay_type max -max_paths 1]]
set whs [get_property SLACK [get_timing_paths -quiet -delay_type min -max_paths 1]]
set dsp [llength [get_cells -quiet -hier -filter {REF_NAME =~ DSP48*}]]
set latch [llength [get_cells -quiet -hier -filter {REF_NAME =~ LD*}]]
report_drc -checks {MDRV-1 LUTLP-1} -file [file join $out drc_audit.rpt]
set drc [llength [get_drc_violations -quiet]]
set period [get_property PERIOD [get_clocks clk]]
set blob [string trim [exec git -C $root hash-object -- $checkpoint]]
set f [open [file join $out audit_metrics.json] w]
puts $f "{\"variant\":\"codec_aligned_hybrid_v1\",\"part\":\"[get_property PART [current_design]]\",\"period_ns\":$period,\"wns_ns\":$wns,\"whs_ns\":$whs,\"dsp\":$dsp,\"latch\":$latch,\"drc\":$drc,\"checkpoint_blob\":\"$blob\"}"
close $f
report_timing -delay_type max -max_paths 20 -file [file join $out critical_setup.rpt]
if {$wns eq "" || $whs eq "" || $wns<0 || $whs<0 || $dsp || $latch || $drc} {error "Native aligned codec audit failed"}
close_design
