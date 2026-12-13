set here [file dirname [file normalize [info script]]]
set root [file normalize [file join $here ../..]]
set_param general.maxThreads 2
foreach variant {baseline karatsuba} {
 create_project -in_memory -part xc7a200tfbg484-3
 if {$variant eq "baseline"} {read_verilog [file join $root rtl/shared/codec/gf256/gf256_mul.v]} else {read_verilog [file join $here gf256_mul_karatsuba.v]}
 synth_design -top gf256_mul -part xc7a200tfbg484-3 -mode out_of_context
 report_utilization -file [file join $here ${variant}_area.rpt]
 close_project
}
