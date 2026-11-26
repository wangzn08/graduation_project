set root [file normalize [file join [file dirname [info script]] ..]]
if {$argc != 1 || [lindex $argv 0] ni {local_prefix root_grid root_grid_peak_rank root_grid_live root_grid_rank_full_gf root_grid_drain_prefetch}} {
    error "Unsupported recovery OOC preset"
}
set variant [lindex $argv 0]
set out [file join $root reports thesis_v51 vivado_decode_ooc_$variant]
file mkdir $out
set fd [open [file join $root scripts kem_qualified_decoder_defines.txt] r]
set defines [split [string trim [read $fd]]]
close $fd
lappend defines HQC_VIVADO HQC_RANK_BUDGET HQC_DIRECT_RECOVERY HQC_DECODE_LOCAL_PREFIX
set root_grid [expr {$variant ne "local_prefix"}]
if {$root_grid} { lappend defines HQC_DECODE_ROOT_GRID }
if {$variant in {root_grid_peak_rank root_grid_rank_full_gf}} { lappend defines HQC_DECODE_RM_PEAK_RANK }
if {$variant eq "root_grid_live"} { lappend defines HQC_DECODE_ROOT_GRID_LIVE }
if {$variant eq "root_grid_rank_full_gf"} { lappend defines HQC_DECODE_GF_FULL_CYCLE }
if {$variant eq "root_grid_drain_prefetch"} { lappend defines HQC_DECODE_WB_DRAIN_PREFETCH }
set sources {}
set fd [open [file join $root sim modelsim_filelist_kem_entropy.f] r]
foreach line [split [read $fd] \n] {
    if {![regexp {^\.\./\.\./project_v1/(src/rtl/(codec/.*|core/gf256.*|mem/hqc_rs_coeff_rf)\.sv)$} [string trim $line] - path]} { continue }
    regsub {/gf256_mul_rom_pair\.sv$} $path {/gf256_mul_decode_bilinear_exp.sv} path
    lappend sources [file join $root $path]
}
close $fd
if {$root_grid} { lappend sources [file join $root src rtl codec hqc_wb_recover_root_grid.sv] }
lappend sources [file join $root sim hqc_decode_v51_ooc.sv]
cd [file join $root sim]
set_property verilog_define $defines [current_fileset]
read_verilog -sv $sources
synth_design -top hqc_decode_v51_ooc -part xc7a200tfbg484-3 -mode out_of_context -max_dsp 0
cd $out
create_clock -name clk -period [expr {1000.0/175.0}] [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
report_utilization -hierarchical -file [file join $out hierarchy_synth.rpt]
opt_design
place_design -directive Explore
phys_opt_design -directive Explore
route_design -directive Explore
report_utilization -file [file join $out utilization_route.rpt]
report_utilization -hierarchical -file [file join $out hierarchy_route.rpt]
report_timing_summary -delay_type min_max -report_unconstrained -file [file join $out timing_route.rpt]
report_route_status -file [file join $out route_status.rpt]
write_checkpoint -force [file join $out post_route.dcp]
