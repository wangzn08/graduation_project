set root [file normalize [file join [file dirname [info script]] ../..]]
file mkdir [file join $root build]
cd [file join $root build]
set part xc7a200tfbg484-3
create_project -in_memory -part $part
set variant [expr {[llength $argv] ? [lindex $argv 0] : "single"}]
if {$variant ni {fused1024 sac1024 single fir fir2 firnative firmem firserial fir9 fir9x3 firsplice gather compact burst gather64 gather32 chunk chunk32}} {error "Unknown single-clock multiplier variant: $variant"}
set module hqc_mul_[expr {$variant eq "chunk32" ? "chunk" : $variant}]
set params {}
if {$variant eq "fir9x3"} {set module hqc_mul_fir; lappend params -generic ONE_STORE=1 -generic NINE_BANK=1 -generic TRIPLE=1 -generic TAPS=2}
if {$variant eq "fir9"} {set module hqc_mul_fir; lappend params -generic ONE_STORE=1 -generic NINE_BANK=1 -generic TAPS=2}
if {$variant eq "firserial"} {set module hqc_mul_fir; lappend params -generic ONE_STORE=1 -generic NATIVE_LOAD=1 -generic SERIAL_RESULT=1 -generic TAPS=2}
if {$variant eq "firmem"} {set module hqc_mul_fir; lappend params -generic ONE_STORE=1 -generic NATIVE_LOAD=1 -generic TAPS=2}
if {$variant eq "firnative"} {set module hqc_mul_fir; lappend params -generic NATIVE_LOAD=1 -generic TAPS=2}
if {$variant eq "firsplice"} {set module hqc_mul_fir; lappend params -generic SPLICE=1 -generic TAPS=2}
if {$variant eq "fir2"} {set module hqc_mul_fir; lappend params -generic TAPS=2}
if {$variant eq "compact"} {set module hqc_mul_gather; lappend params -generic COMPACT=1 -generic DIGIT=64}
if {$variant eq "burst"} {set module hqc_mul_gather; lappend params -generic DIRECT_RETIRE=1}
if {$variant in {gather64 gather32}} {
    set module hqc_mul_gather
    lappend params -generic DIGIT=[string range $variant 6 end]
}
if {$variant eq "chunk32"} {lappend params -generic CHUNK_BITS=32}
set period [expr {[llength $argv]>1 ? double([lindex $argv 1]) : 8.0}]
set label [expr {$period==8.0 ? $variant : [format "%s_%gm" $variant [expr {round(1000.0/$period)}]]}]
if {$module eq "hqc_mul_fir"} {
    read_verilog ../rtl/shared/multiplier/hqc_fir9_window.v
    read_verilog ../rtl/shared/multiplier/hqc_mul_fir.v
} elseif {$variant in {sac1024 fused1024}} {
    read_verilog -sv ../rtl/shared/multiplier/experiments/${module}.sv
} else {
    read_verilog -sv ../experiments/multiplier/${module}.sv
}
set f [open ${label}_mul.xdc w]
puts $f [format {create_clock -name clk -period %.4f [get_ports clk]} $period]
puts $f {set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]}
close $f
read_xdc ${label}_mul.xdc
synth_design -mode out_of_context -top $module {*}$params -part $part -generic MAX_W=76 -generic READ_AHEAD=2 -generic RESIDENT_PRODUCT=1 -generic STREAM_RESULT_PORT=1 -generic WINDOW_MODE=1
opt_design
place_design
phys_opt_design
route_design
report_timing_summary -file ${label}_mul_timing.rpt
report_utilization -file ${label}_mul_area.rpt
report_route_status -file ${label}_mul_route.rpt
write_checkpoint -force ${label}_mul_routed.dcp
