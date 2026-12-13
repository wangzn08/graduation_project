open_checkpoint latest/build/sac1024_mul_routed.dcp
set f [open latest/build/sac1024_logic_names.txt w]
foreach c [get_cells -hierarchical -filter {REF_NAME =~ LUT?}] {
    puts $f [get_property NAME $c]
}
close $f
