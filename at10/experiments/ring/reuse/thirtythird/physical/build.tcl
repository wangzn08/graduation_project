# 第33轮。在 XC7A200T-3 上独立实现三档共享 KEM，仅使用顶层 clk。
set_param general.maxThreads 4
set phase [lindex $argv 0]
if {$phase eq "synth"} {
    create_project -in_memory -part xc7a200tfbg484-3
    set f [open rtl/sources.f r]
    foreach line [split [string trim [read $f]] "\n"] {
        if {[file extension $line] eq ".sv"} {
            read_verilog -sv $line
        } else {
            read_verilog $line
        }
    }
    close $f
    read_xdc clock.xdc
    synth_design -top hqc_tri_kem -mode out_of_context -part xc7a200tfbg484-3 -flatten_hierarchy rebuilt
    report_utilization -hierarchical -file synth_hier.rpt
    report_utilization -file synth_area.rpt
    report_timing_summary -report_unconstrained -file synth_timing.rpt
    write_checkpoint -force synth.dcp
    puts "SYNTH_COMPLETE"
} elseif {$phase eq "route"} {
    open_checkpoint synth.dcp
    # 综合时采样乘加的单条逻辑延迟已超过 5 ns。两版同用 10 ns 引导放置。
    # 完成走线后立即恢复 5 ns，保留真实违例，再复核达到余量的周期。
    create_clock -name clk -period 10.000 [get_ports clk]
    opt_design
    place_design
    phys_opt_design
    route_design
    report_timing_summary -report_unconstrained -file placement_target.rpt
    create_clock -name clk -period 5.000 [get_ports clk]
    write_checkpoint -force routed.dcp
    close_design
    open_checkpoint routed.dcp
    report_route_status -file route.rpt
    report_utilization -hierarchical -file area_hier.rpt
    report_utilization -file area.rpt
    report_timing_summary -report_unconstrained -file timing.rpt
    write_verilog -mode funcsim -force physical.v
    puts "ROUTE_COMPLETE"
} elseif {$phase eq "speed"} {
    open_checkpoint routed.dcp
    if {[llength [get_clocks]] != 1 || [get_property PERIOD [get_clocks clk]] != 5.000} {error "clock"}
    proc slack {kind} {return [get_property SLACK [get_timing_paths -max_paths 1 -delay_type $kind]]}
    set estimate [expr {25*int((5000-[slack max]*1000)/25)}]
    set found 0
    for {set ps $estimate} {$ps<=100000} {incr ps 25} {
        create_clock -name clk -period [format "%.3f" [expr {$ps/1000.0}]] [get_ports clk]
        set w [slack max]
        set h [slack min]
        puts "TRIAL $ps $w $h"
        if {$h<0} {error "negative hold"}
        if {$w>=0.015} {set found 1; break}
    }
    if {!$found} {error "no period met margin"}
    write_checkpoint -force speed.dcp
    close_design
    open_checkpoint speed.dcp
    if {[llength [get_clocks]]!=1 || [slack max]<0.015 || [slack min]<0} {error "bad reopen"}
    report_timing_summary -report_unconstrained -file speed.rpt
    report_timing -max_paths 25 -file top25.rpt
    report_clocks -file clocks.rpt
    write_verilog -mode funcsim -force speed.v
    puts "SPEED_COMPLETE $ps"
} else {error "unknown phase"}
