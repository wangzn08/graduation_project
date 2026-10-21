# Name-based mapped-cell inventory, not an exclusive logic-cone attribution.
if {$argc != 2} { error "usage: audit_lut_names.tcl checkpoint output_dir" }
open_checkpoint [lindex $argv 0]
set out [lindex $argv 1]
file mkdir $out
set fp [open [file join $out mapped_cells.tsv] w]
puts $fp "name\tprimitive\tgroup"
set counts [dict create]
foreach cell [get_cells -hierarchical -filter {IS_PRIMITIVE == 1}] {
    set ref [get_property REF_NAME $cell]
    if {![regexp {^(LUT[1-6]|LUT6_2|RAM(32|64|128|256)|FD|MUXF|CARRY)} $ref]} { continue }
    set name [get_property NAME $cell]
    set parts [split $name /]
    set leaf [lindex $parts end]
    regsub -all {\[[0-9]+\]} $leaf {[]} leaf
    regsub {(_i_[0-9]+.*|_reg.*)$} $leaf {} leaf
    set group "[join [lrange $parts 0 end-1] /]/$leaf"
    puts $fp "$name\t$ref\t$group"
    dict incr counts "$group\t$ref"
}
close $fp
set fp [open [file join $out name_groups.tsv] w]
puts $fp "group\tprimitive\tcount"
dict for {key value} $counts { puts $fp "$key\t$value" }
close $fp
close_design
