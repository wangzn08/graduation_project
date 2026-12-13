open_checkpoint mul_at_routed.dcp
set f [open mul_luts.tsv w]
foreach c [get_cells -hier -filter {REF_NAME =~ LUT*}] {puts $f "[get_property NAME $c]\t[get_property REF_NAME $c]"}
close $f
