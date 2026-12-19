# 第三十三轮。单次 OOC 综合，只读四个独立 RAM，不执行布局布线。
set_param general.maxThreads 2
create_project -in_memory -part xc7a200tfbg484-3
read_verilog -sv hqc_memory_probe.sv
read_xdc clock.xdc
synth_design -mode out_of_context -top hqc_memory_probe -part xc7a200tfbg484-3 -flatten_hierarchy none
report_utilization -hierarchical -file hierarchy.rpt
foreach inst {branch_512 mux_512 branch_1024 mux_1024} {
    if {[llength [get_cells -quiet $inst]] != 1} {error "Missing instance $inst"}
}
foreach cell [get_cells -quiet -hierarchical -filter {REF_NAME =~ RAMB*}] {
    set modes {}
    foreach port {WRITE_MODE_A WRITE_MODE_B} {
        if {[lsearch -exact [list_property $cell] $port]>=0} {lappend modes [get_property $port $cell]}
    }
    puts "BLOCK $cell [get_property REF_NAME $cell] $modes"
}
puts "MEMORY_SYNTH_COMPLETE"
