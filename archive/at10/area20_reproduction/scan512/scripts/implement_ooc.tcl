set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir [file join $root build]
cd [file join $root build]
set part xc7a200tfbg484-3
create_project -in_memory -part $part
set f [open ../rtl/sources.f]
foreach src [split [string trim [read $f]] "\n"] {read_verilog ../[string trim $src]}
close $f
read_xdc ../constraints/hqc_kem_top.xdc
set_param general.maxThreads 4
synth_design -top hqc_kem_top -part $part -mode out_of_context -flatten_hierarchy rebuilt -directive AreaOptimized_high
opt_design
place_design
phys_opt_design
route_design
report_route_status -file ooc_route.rpt
report_timing_summary -report_unconstrained -file ooc_timing.rpt
report_utilization -file ooc_area.rpt
report_utilization -hierarchical -file ooc_area_hier.rpt

write_checkpoint -force routed.dcp
source {E:/graduation_project/hqc_prj/at10/experiments/vector_store/check_routed_clocks.tcl}
