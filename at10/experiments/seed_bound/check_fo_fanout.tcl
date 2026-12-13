# 在实际布线检查点上跟踪 FO 比较结果的全部时序扇出，包含寄存器反馈。
# 参数为 routed.dcp。若遇到未分类的时序端点，检查直接报错。
open_checkpoint [lindex $argv 0]
set flags [get_cells -hier -filter {IS_PRIMITIVE && (NAME =~ *fo_mismatch_q_reg* || NAME =~ *g_fo_pipeline*bad_q_reg*) && REF_NAME =~ FD*}]
if {[llength $flags] != 9} { error "Expected one sticky flag and eight comparison registers" }
set seen {}
set outputs {}
set frontier $flags
while {[llength $frontier] > 0} {
    set next {}
    set pins [get_pins -of_objects $frontier -filter {REF_PIN_NAME == Q}]
    foreach cell $frontier { dict set seen $cell 1 }
    foreach endpoint [all_fanout -flat -trace_arcs all -endpoints_only -from $pins] {
        if {[get_property CLASS $endpoint] eq "port"} {
            if {![regexp {^k_out\[[0-9]+\]$} $endpoint]} {
                error "Unexpected output port: $endpoint"
            }
            dict set outputs $endpoint 1
        } else {
            set sink [get_cells -of_objects $endpoint]
            if {![string match FD* [get_property REF_NAME $sink]] ||
                ![regexp {(fo_mismatch_q_reg|g_fo_pipeline.*bad_q_reg|k_dec_q_reg)} $sink]} {
                error "Unexpected sequential sink: $sink ($endpoint)"
            }
            if {![dict exists $seen $sink]} { dict set next $sink 1 }
        }
    }
    set frontier [dict keys $next]
}
if {[dict size $outputs] != 256} { error "Expected all 256 result bits, found [dict size $outputs]" }
puts "FO_FANOUT_PASS roots=[llength $flags] registers=[dict size $seen] output_key_bits=[dict size $outputs]"
