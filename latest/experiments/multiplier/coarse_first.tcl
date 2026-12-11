# 八路移位实验。先按 16 位块选出 143 位，再做 0..15 位细移。
# 从正式 RTL 生成实验副本，只替换 funnel_shift；使用与 reference 相同的 OOC 设置。
set here [file normalize [file dirname [info script]]]
set trial [file normalize [file join $here ../../build/arch_trials]]
file mkdir $trial
set src [open [file join $here ../../rtl/shared/multiplier/hqc_sparse_mul_b128_l8.v] r]
set original [read $src]
close $src
set replaced [regsub {reg \[\(2 \* B\) - 1:0\] joined_words;} $original {& reg [B+14:0] coarse_window;} variant]
if {$replaced != 1} {error "Missing shift declaration"}
set replaced [regsub {funnel_shift = joined_words >> shift;} $variant {coarse_window = joined_words >> {shift[6:4],4'b0};
            funnel_shift = coarse_window >> shift[3:0];} variant]
if {$replaced != 1} {error "Missing shift body"}
set dest [open [file join $trial coarse_first.v] w]
puts -nonewline $dest $variant
close $dest
set argv {coarse_first}
source [file join $here synth.tcl]
