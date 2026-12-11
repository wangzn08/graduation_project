set here [file normalize [file dirname [info script]]]
set trial [file join $here ../../build/arch_trials]
cd $trial
set variants {reference four bank1 bank4 packed phase4 four_kem}
if {[llength $argv]} {set variants $argv}
foreach variant $variants {
    create_project -in_memory -part xc7a200tfbg484-3
    set fd [open experiments.xdc w]
    puts $fd {create_clock -period 8.000 -name clk [get_ports clk]}
    if {$variant in {fold512 ring512}} {
        puts $fd {create_clock -name clk_fast -period 4.000 -waveform {2.000 4.000} [get_ports clk_fast]}
    }
    close $fd
    read_xdc experiments.xdc
    if {$variant in {reference coarse_first shift_low4 shift_high3 shift_zero write_window_mul write_window_hybrid write_window_guarded}} {
        if {$variant eq "reference"} {
            read_verilog $here/../../rtl/shared/multiplier/hqc_sparse_mul_b128_l8.v
        } elseif {$variant in {write_window_mul write_window_hybrid write_window_guarded}} {
            read_verilog -sv $here/hqc_window_slot_bank.sv
            read_verilog ${variant}.v
        } elseif {$variant eq "coarse_first"} {
            read_verilog coarse_first.v
        } else {
            # Diagnostic only. Restrict the final funnel without changing scheduling.
            set select [dict get {shift_low4 {shift[3:0]} shift_high3 {{shift[6:4],4'b0}} shift_zero {7'd0}} $variant]
            set src [open $here/../../rtl/shared/multiplier/hqc_sparse_mul_b128_l8.v r]
            set rtl [read $src]
            close $src
            if {[regsub -all {funnel_shift = joined_words >> shift;} $rtl "funnel_shift = joined_words >> $select;" modified] != 1} {
                error "Expected exactly one funnel shift in the reference RTL"
            }
            set generated [open ${variant}.v w]
            puts -nonewline $generated $modified
            close $generated
            read_verilog ${variant}.v
        }
        synth_design -top hqc_sparse_mul_b128_l8 -mode out_of_context -generic MAX_W=76 -generic READ_AHEAD=2 -generic RESIDENT_PRODUCT=1 -generic STREAM_RESULT_PORT=1 -generic WINDOW_MODE=1
    } elseif {$variant in {win1_ref win1_pre win8_ref win8_pre}} {
        read_verilog -sv $here/write_windows.sv
        set top [expr {[string match win8* $variant] ? "write_windows_eight" : "write_windows"}]
        synth_design -top $top -mode out_of_context -generic PREPARE=[string match *_pre $variant]
    } elseif {$variant eq "four"} {
        read_verilog -sv [list $here/hqc_retire_ram16.sv project_v1/src/rtl/core/hqc_sparse_mul_b128_l4_screen.sv]
        synth_design -top hqc_sparse_mul_b128_l8 -mode out_of_context -verilog_define HQC_SHARED_FUNNEL -generic MAX_W=76 -generic WINDOW_MODE=1 -generic READ_AHEAD=2 -generic RESIDENT_PRODUCT=1
    } elseif {$variant eq "four_kem"} {
        read_verilog -sv [list $here/hqc_retire_ram16.sv four_engine.sv four_top.sv]
        synth_design -top hqc_sparse_mul_b128_l8 -mode out_of_context -generic MAX_W=76 -generic READ_AHEAD=2 -generic RESIDENT_PRODUCT=1 -generic STREAM_RESULT_PORT=1 -generic WINDOW_MODE=1
    } elseif {$variant in {wide fold512 ring512}} {
        read_verilog -sv [list $here/hqc_ring512_accum.sv $here/hqc_fold512_accum.sv $here/hqc_mul_wide.sv]
        synth_design -top hqc_mul_wide -mode out_of_context -generic FOLD512=[lsearch -exact {wide fold512 ring512} $variant]
    } elseif {$variant eq "phase4"} {
        read_verilog -sv [list $here/prealign_bank.sv $here/hqc_mul_phase4.sv]
        synth_design -top hqc_mul_phase4 -mode out_of_context
    } else {
        read_verilog -sv $here/prealign_bank.sv
        set phases [expr {$variant eq "bank1" ? 1 : 4}]
        set packed [expr {$variant eq "packed"}]
        synth_design -top prealign_bank -mode out_of_context -generic PHASES=$phases -generic PACKED=$packed
    }
    report_utilization -file ${variant}_area.rpt
    report_timing_summary -file ${variant}_synth_timing.rpt
    close_project
}
