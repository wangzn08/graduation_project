# 第三十六轮。只实现三档单时钟整机，综合与布线复核均禁止 DSP。
set_param general.maxThreads 4
set phase [lindex $argv 0]
proc check_dsp {} {
    set cells [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP*}]
    if {[llength $cells] != 0} {error "unexpected DSP cells: $cells"}
    puts "ZERO_DSP_CONFIRMED"
}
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
    synth_design -top [lindex $argv 1] -mode out_of_context -part xc7a200tfbg484-3 -flatten_hierarchy rebuilt -max_dsp 0
    check_dsp
    report_utilization -hierarchical -file synth_hier.rpt
    report_utilization -file synth_area.rpt
    report_timing_summary -report_unconstrained -file synth_timing.rpt
    set fp [open setup.tsv w]
    foreach path [get_timing_paths -max_paths 2000 -delay_type max] {
        puts $fp [join [list [get_property SLACK $path] [get_property STARTPOINT_PIN $path] [get_property ENDPOINT_PIN $path]] "\t"]
    }
    close $fp
    write_checkpoint -force synth.dcp
    puts "SYNTH_COMPLETE"
} elseif {$phase eq "route"} {
    open_checkpoint synth.dcp
    # 约束可在放置时收紧，最终统一回到 5 ns 复查，再在同一布线上搜索周期。
    if {[file exists guide]} {
        set f [open guide r]
        set ns [string trim [read $f]]
        close $f
        create_clock -name clk -period $ns [get_ports clk]
    }
    opt_design

    # Vivado 2019.1 曾把忙态门控从输出端推到内部扇出。
    set ready_cell [get_cells -quiet cmd_ready_INST_0]
    set ready_net [get_nets -quiet cmd_ready]
    if {[llength $ready_cell] != 1 || [llength $ready_net] != 1} {error "cmd_ready driver missing"}
    set_property DONT_TOUCH TRUE $ready_cell
    set_property DONT_TOUCH TRUE $ready_net
    puts "CMD_READY_DRIVER_PROTECTED"
    place_design
    phys_opt_design
    route_design
    if {[get_property SLACK [get_timing_paths -max_paths 1]]<0} {phys_opt_design -directive Explore}
    report_timing_summary -report_unconstrained -file placement_target.rpt
    create_clock -name clk -period 5.000 [get_ports clk]
    write_checkpoint -force routed.dcp
    close_design
    open_checkpoint routed.dcp
    check_dsp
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
    check_dsp
    if {[llength [get_clocks]]!=1 || [slack max]<0.015 || [slack min]<0} {error "bad reopen"}
    report_timing_summary -report_unconstrained -file speed.rpt
    report_timing -max_paths 25 -file top25.rpt
    report_clocks -file clocks.rpt
    write_verilog -mode funcsim -force speed.v
    puts "SPEED_COMPLETE $ps"
} else {error "unknown phase"}
