set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
open_checkpoint [file join $root project_v1.runs synth_1 hqc_kem_top.dcp]
set fp [open [file join $root reports keccak_cell_inventory.txt] w]
set scope u_sponge/u_kec/u_a
set cells [get_cells -quiet -hierarchical -filter "NAME =~ ${scope}/* && REF_NAME =~ LUT*"]
array set counts {}
foreach cell $cells {
    set ref [get_property REF_NAME $cell]
    if {![info exists counts($ref)]} { set counts($ref) 0 }
    incr counts($ref)
}
puts $fp "LUT_TOTAL=[llength $cells]"
foreach ref [lsort [array names counts]] { puts $fp "$ref=$counts($ref)" }
puts $fp "\nALL_CELLS"
foreach cell $cells { puts $fp $cell }
close $fp
close_design
