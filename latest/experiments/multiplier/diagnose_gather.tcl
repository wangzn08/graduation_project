# 诊断实验：同一综合口径下去掉 64 位细移位，测量面积变化。旁路网表不计算正确乘积。
set here [file dirname [file normalize [info script]]]
set build [file normalize [file join $here ../../build/arch_trials/gather_diagnosis]]
file mkdir $build
cd $build
set f [open [file join $here hqc_mul_gather.sv] r]
set src [read $f]
close $f
set needle {aligned<=pair>>read_fine;}
if {[regexp -all -- $needle $src] != 1} {error "Unexpected shifter source"}
foreach variant {full no_fine} {
    set local [file join $build ${variant}.sv]
    set f [open $local w]
    if {$variant eq "full"} {puts $f $src} else {
        puts $f [string map [list $needle {aligned<=pair[DIGIT-1:0];}] $src]
    }
    close $f
    create_project -in_memory -part xc7a200tfbg484-3
    read_verilog -sv $local
    set f [open diagnostic.xdc w]
    puts $f {create_clock -period 8.000 -name clk [get_ports clk]}
    close $f
    read_xdc diagnostic.xdc
    synth_design -mode out_of_context -top hqc_mul_gather -generic DIGIT=64 -generic COMPACT=1
    report_utilization -file ${variant}_area.rpt
    close_project
}

