# 从第六版已布线检查点出发，测试更接近 AT 目标的优化约束。
set_param general.maxThreads 4
open_checkpoint ../zeta/routed.dcp
proc snapshot {stage} {
    create_clock -name clk -period 5.000 [get_ports clk]
    report_timing_summary -report_unconstrained -file ${stage}_timing.rpt
    report_utilization -file ${stage}_area.rpt
    report_route_status -file ${stage}_route.rpt
    write_verilog -mode funcsim -force ${stage}.v
    puts "POLISH $stage [get_property SLACK [get_timing_paths -max_paths 1 -delay_type max]] [get_property SLACK [get_timing_paths -max_paths 1 -delay_type min]]"
}
snapshot initial
create_clock -name clk -period 4.775 [get_ports clk]
phys_opt_design -directive AggressiveExplore
snapshot final
write_checkpoint -force polished.dcp
puts "POLISH_COMPLETE"
