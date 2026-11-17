set root [file normalize [file join [file dirname [info script]] ..]]
set variant [lindex $argv 0]
open_checkpoint [file join $root reports $variant post_synth.dcp]
set counts [dict create]
set samples [dict create]
foreach cell [get_cells -hier -filter {REF_NAME =~ LUT* && NAME =~ u_rm/*}] {
    set name [get_property NAME $cell]
    set key [regsub -all {\[[0-9]+\]} $name {[]}]
    set key [regsub {_i_[0-9]+.*$} $key {}]
    dict incr counts $key
    if {![dict exists $samples $key]} {dict set samples $key $name}
}
set rows {}
dict for {key count} $counts {lappend rows [list $count $key [dict get $samples $key]]}
foreach row [lsort -integer -decreasing -index 0 $rows] {puts "LUT_GROUP $row"}
close_design
