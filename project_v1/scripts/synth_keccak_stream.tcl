set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports]
file mkdir $reports

read_verilog -sv [file join $root src rtl hash hqc_keccak_lane_ram.sv]
read_verilog -sv [file join $root src rtl hash hqc_keccak_stream_core.sv]
set_property verilog_define {HQC_VIVADO} [current_fileset]
synth_design -top hqc_keccak_stream_core -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0
report_utilization -hierarchical -file [file join $reports keccak_stream_leaf_utilization.rpt]

set dsp [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]
set luts [llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ LUT*}]]
set fp [open [file join $reports keccak_stream_leaf_gate.txt] w]
puts $fp "LUT_COUNT=$luts"
puts $fp "DSP48_COUNT=[llength $dsp]"
close $fp
if {[llength $dsp] != 0} { error "Keccak stream leaf uses DSP" }
if {$luts >= 6000} { error "Keccak stream leaf LUT count $luts exceeds 5999" }
