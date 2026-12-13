set here [file dirname [file normalize [info script]]]
set root [file normalize [file join $here ../..]]
set build [file join $root build/control_onehot]
file mkdir $build
cd $build
set_param general.maxThreads 4
set part xc7a200tfbg484-3
create_project -in_memory -part $part
set f [open [file join $root rtl/sources.f]]
foreach src [split [string trim [read $f]] "\n"] {
 if {[string trim $src] eq "rtl/kem/hqc_kem_seq_fast.v"} {read_verilog [file join $here onehot_seq.v]} else {read_verilog [file join $root [string trim $src]]}
}
close $f
read_xdc [file join $root constraints/hqc_kem_top.xdc]
synth_design -top hqc_kem_top -part $part -mode out_of_context -flatten_hierarchy rebuilt
report_utilization -file synth_area.rpt
report_utilization -hierarchical -file synth_hier.rpt
write_checkpoint -force synthesized.dcp
opt_design
place_design
phys_opt_design
route_design
phys_opt_design -directive AggressiveExplore
report_route_status -file route.rpt
report_timing_summary -report_unconstrained -file timing.rpt
report_utilization -file area.rpt
report_utilization -hierarchical -file hier.rpt
write_checkpoint -force routed.dcp
