set root [file normalize [file join [file dirname [info script]] ../..]]
file mkdir [file join $root build]
cd [file join $root build]
set part xc7a200tfbg484-3
create_project -in_memory -part $part
set variant [expr {[llength $argv] ? [lindex $argv 0] : "single"}]
if {$variant ni {single gather burst gather64 gather32 chunk chunk32}} {error "Expected single or chunk"}
set module hqc_mul_[expr {$variant eq "chunk32" ? "chunk" : $variant}]
set params {}
if {$variant eq "burst"} {set module hqc_mul_gather; lappend params -generic DIRECT_RETIRE=1}
if {$variant in {gather64 gather32}} {
    set module hqc_mul_gather
    lappend params -generic DIGIT=[string range $variant 6 end]
}
if {$variant eq "chunk32"} {lappend params -generic CHUNK_BITS=32}
read_verilog -sv ../experiments/multiplier/${module}.sv
set f [open ${variant}_mul.xdc w]
puts $f {create_clock -name clk -period 8.000 [get_ports clk]}
puts $f {set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]}
close $f
read_xdc ${variant}_mul.xdc
synth_design -mode out_of_context -top $module {*}$params -part $part -generic MAX_W=76 -generic READ_AHEAD=2 -generic RESIDENT_PRODUCT=1 -generic STREAM_RESULT_PORT=1 -generic WINDOW_MODE=1
opt_design
place_design
phys_opt_design
route_design
report_timing_summary -file ${variant}_mul_timing.rpt
report_utilization -file ${variant}_mul_area.rpt
report_route_status -file ${variant}_mul_route.rpt
write_checkpoint -force ${variant}_mul_routed.dcp
