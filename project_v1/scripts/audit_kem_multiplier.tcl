# Attribute mapped primitives by their preserved source-name scope.
set root [file normalize [file join [file dirname [info script]] ..]]
set candidates [glob -directory [file join $root reports l8_window] -types d *_hybrid_codec]
if {[llength $candidates] != 1} {error "Ambiguous integrated baseline"}
open_checkpoint [file join [lindex $candidates 0] post_synth.dcp]
set out [file join $root reports kem_multiplier_audit]
file mkdir $out
set f [open [file join $out cells.tsv] w]
puts $f "name\tprimitive\tbucket"
array set count {}
foreach c [get_cells -hier -filter {IS_PRIMITIVE == 1}] {
    set name [get_property NAME $c]
    if {![string match "*/u_mul/*" $name]} {continue}
    set ref [get_property REF_NAME $c]
    set bucket datapath_control
    if {[string match "*/g_window/*" $name]} {
        set bucket retirement_window
        if {[string match "*result_mem*" $name]} {set bucket result_bram}
    }
    if {[string match "*/g_read_ahead*" $name]} {set bucket operand_prefetch}
    puts $f "$name\t$ref\t$bucket"
    if {![info exists count($bucket,$ref)]} {set count($bucket,$ref) 0}
    incr count($bucket,$ref)
}
close $f
set f [open [file join $out counts.tsv] w]
puts $f "bucket,primitive\tcount"
foreach k [lsort [array names count]] {puts $f "$k\t$count($k)"}
close $f
close_design
