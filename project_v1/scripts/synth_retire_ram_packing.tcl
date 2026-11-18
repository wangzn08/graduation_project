set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports retire_ram_packing]
file mkdir $out
foreach packed {0 1} {
    create_project -in_memory -part xc7a200tfbg484-3
    read_verilog -sv [file join $root src rtl core hqc_retire_ram16_packed.sv]
    read_verilog -sv [file join $root sim hqc_retire_ram_area.sv]
    synth_design -top hqc_retire_ram_area -part xc7a200tfbg484-3 -mode out_of_context \
        -generic PACKED=$packed -flatten_hierarchy rebuilt -max_dsp 0 -directive AreaOptimized_high
    create_clock -name clk -period 8 [get_ports clk]
    report_utilization -file [file join $out variant_$packed.rpt]
    report_utilization -hierarchical -file [file join $out hierarchy_$packed.rpt]
    write_checkpoint -force [file join $out variant_$packed.dcp]
    close_project
}
