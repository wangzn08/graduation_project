# 在同一整机布线上重新计时。替换原顶层时钟，同时更新下降沿和脉宽检查。
set last_failed 6.667
foreach period {7.000 7.500 8.000 8.500 9.000 9.500 10.000 11.000 12.000 14.000 16.000 20.000 25.000 32.000 40.000} {
    create_clock -name clk -period $period [get_ports clk]
    set report [format {routed_%05dps_timing.rpt} [expr {round($period*1000)}]]
    report_timing_summary -report_unconstrained -file $report
    set setup [get_timing_paths -delay_type max -max_paths 1 -nworst 1]
    set hold [get_timing_paths -delay_type min -max_paths 1 -nworst 1]
    if {[llength $setup] && [llength $hold] && [get_property SLACK $setup] >= 0 && [get_property SLACK $hold] >= 0} {
        # 在同一个 DCP 上重新分析每个试探周期，保留 0.01 ns 内的收敛端。
        set low [expr {int(round(1000*$last_failed))}]
        set high [expr {int(round(1000*$period))}]
        while {$high-$low > 10} {
            set probe [expr {($high+$low)/2}]
            create_clock -name clk -period [format %.3f [expr {$probe/1000.0}]] [get_ports clk]
            set setup [get_timing_paths -delay_type max -max_paths 1 -nworst 1]
            set hold [get_timing_paths -delay_type min -max_paths 1 -nworst 1]
            if {[llength $setup] && [llength $hold] && [get_property SLACK $setup] >= 0 && [get_property SLACK $hold] >= 0} {
                set high $probe
            } else {
                set low $probe
            }
        }
        create_clock -name clk -period [format %.3f [expr {$high/1000.0}]] [get_ports clk]
        report_timing_summary -report_unconstrained -file [format {routed_%05dps_timing.rpt} $high]
        break
    }
    set last_failed $period
}
