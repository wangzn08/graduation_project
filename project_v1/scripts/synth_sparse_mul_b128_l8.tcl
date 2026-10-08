set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports]
set window_mode 0
if {[info exists ::env(HQC_L8_WINDOW)]} { set window_mode $::env(HQC_L8_WINDOW) }
if {$window_mode} { set reports [file join $reports l8_window] }
file mkdir $reports

set harness [file join $reports l8_sparse_mul_synth_top.sv]
set fp [open $harness w]
puts $fp {
module hqc_sparse_mul_b128_l8_synth_top #(parameter bit WINDOW_MODE = 0) (
    input logic clk,
    input logic rst_n,
    input logic load_idx,
    input logic [6:0] idx_addr,
    input logic [14:0] idx_data,
    input logic load_src,
    input logic [7:0] src_addr,
    input logic [127:0] src_data,
    input logic start,
    input logic [6:0] weight,
    output logic busy,
    output logic done,
    output logic [127:0] result_data
);
    logic [7:0] operand_re;
    logic [5:0] operand_row [0:7];
    wire [127:0] operand_rdata [0:7];
    logic [7:0] operand_rvalid;
    logic [127:0] unused_scalar_rdata;
    logic unused_scalar_rvalid;
    logic [127:0] unused_aux_rdata;
    logic unused_aux_rvalid;

    logic [3:0] idx_wr_valid;
    logic [6:0] idx_wr_addr [0:3];
    logic [14:0] idx_wr_data [0:3];
    logic idx_re;
    logic [3:0] idx_group;
    wire [14:0] idx_rdata [0:7];
    logic [7:0] idx_rvalid;

    logic result_we;
    logic [7:0] result_waddr;
    logic [127:0] result_wdata;

    assign idx_wr_valid = {3'b000, load_idx};
    assign idx_wr_addr[0] = idx_addr;
    assign idx_wr_data[0] = idx_data;
    for (genvar lane = 1; lane < 4; lane++) begin : g_unused_write
        assign idx_wr_addr[lane] = '0;
        assign idx_wr_data[lane] = '0;
    end

    hqc_vec128_interleaved8 u_vectors (
        .clk,
        .rst(!rst_n),
        .scalar_slot(hqc_kem_pkg::SLOT0),
        .scalar_addr(src_addr),
        .scalar_we(load_src),
        .scalar_re(1'b0),
        .scalar_wdata(src_data),
        .scalar_rdata(unused_scalar_rdata),
        .scalar_rvalid(unused_scalar_rvalid),
        .aux_slot(hqc_kem_pkg::SLOT0),
        .aux_addr('0),
        .aux_re(1'b0),
        .aux_rdata(unused_aux_rdata),
        .aux_rvalid(unused_aux_rvalid),
        .mul_slot(hqc_kem_pkg::SLOT0),
        .mul_re(operand_re),
        .mul_row(operand_row),
        .mul_rdata(operand_rdata),
        .mul_rvalid(operand_rvalid)
    );

    hqc_mul_idx_store8 u_indices (
        .clk, .rst(!rst_n),
        .wr_valid(idx_wr_valid), .wr_addr(idx_wr_addr),
        .wr_data(idx_wr_data),
        .rd_en(idx_re), .rd_group(idx_group),
        .rd_data(idx_rdata), .rd_valid(idx_rvalid)
    );

    hqc_sparse_mul_b128_l8 #(.WINDOW_MODE(WINDOW_MODE)) u_dut (
        .clk, .rst_n, .start, .weight,
        .idx_re, .idx_group, .idx_rdata, .idx_rvalid,
        .src_re(operand_re), .src_row(operand_row),
        .src_rdata(operand_rdata), .src_rvalid(operand_rvalid),
        .result_we, .result_waddr, .result_wdata,
        .busy, .done
    );

    hqc_vec128_bram u_result (
        .clk, .rst(!rst_n),
        .we(result_we), .waddr(result_waddr), .wdata(result_wdata),
        .re(1'b1), .raddr(result_waddr),
        .rdata(result_data), .rvalid()
    );
endmodule
}
close $fp

read_verilog -sv [file join $root src rtl common hqc_kem_pkg.sv]
read_verilog -sv [file join $root src rtl mem hqc_vec128_bram.sv]
read_verilog -sv [file join $root src rtl mem hqc_vec128_interleaved8.sv]
read_verilog -sv [file join $root src rtl mem hqc_mul_idx_store8.sv]
read_verilog -sv [file join $root src rtl core hqc_sparse_mul_b128_l8.sv]
read_verilog -sv $harness
set_property verilog_define {HQC_VIVADO} [current_fileset]

synth_design -top hqc_sparse_mul_b128_l8_synth_top \
    -generic WINDOW_MODE=$window_mode \
    -part xc7a200tfbg484-3 -mode out_of_context \
    -flatten_hierarchy rebuilt -max_dsp 0
create_clock -name clk -period 6.667 [get_ports clk]

set utilization_path [file join $reports l8_sparse_mul_utilization.rpt]
report_utilization -hierarchical -file $utilization_path
report_ram_utilization -file [file join $reports l8_sparse_mul_ram.rpt]
report_timing_summary -delay_type min_max -max_paths 10 \
    -file [file join $reports l8_sparse_mul_timing_synth.rpt]

set dsp_count [llength [get_cells -quiet -hierarchical \
    -filter {REF_NAME =~ DSP48*}]]
set lut_count [llength [get_cells -quiet -hierarchical \
    -filter {REF_NAME =~ LUT*}]]
set dut_lut_count [llength [get_cells -quiet -hierarchical \
    -filter {NAME =~ u_dut/* && REF_NAME =~ LUT*}]]
set ff_count [llength [get_cells -quiet -hierarchical \
    -filter {REF_NAME =~ FD*}]]
set ramb18_count [llength [get_cells -quiet -hierarchical \
    -filter {REF_NAME == RAMB18E1}]]
set ramb36_count [llength [get_cells -quiet -hierarchical \
    -filter {REF_NAME == RAMB36E1}]]
set lutram_count [llength [get_cells -quiet -hierarchical \
    -filter {REF_NAME == RAM64X1D}]]

if {$dsp_count != 0} { error "L8 multiplier uses DSP resources" }
set expected_ramb36 [expr {$window_mode ? 36 : 50}]
if {$ramb36_count != $expected_ramb36} {
    error "L8 shared memory BRAM mapping changed: expected $expected_ramb36 RAMB36E1, got $ramb36_count"
}
if {!$window_mode && $lutram_count != 0} {
    error "L8 shared vector storage regressed to RAM64X1D"
}
if {![info exists ::env(HQC_L8_DUT_LUT_LIMIT)]} {
    error "HQC_L8_DUT_LUT_LIMIT must be set by the PowerShell wrapper"
}
if {$dut_lut_count >= $::env(HQC_L8_DUT_LUT_LIMIT)} {
    error "L8 u_dut LUT primitive gate failed: count=$dut_lut_count limit=$::env(HQC_L8_DUT_LUT_LIMIT)"
}

set old_l4 [get_cells -quiet -hierarchical -filter {REF_NAME =~ *l4*}]
set old_images [get_cells -quiet -hierarchical -filter {NAME =~ *g_mul_image*}]
set old_operand [get_cells -quiet -hierarchical -filter {NAME =~ *u_operand*}]
if {[llength $old_l4] != 0 || [llength $old_images] != 0 ||
    [llength $old_operand] != 0} {
    error "Legacy L4 multiplier or materialized operand storage remains"
}

set fp [open [file join $reports l8_sparse_mul_gate.txt] w]
puts $fp "ARCHITECTURE=L8_SHARED_LOW_BIT_INTERLEAVED_FIXED_NEIGHBOR_BANKS"
puts $fp "LOGICAL_OPERAND_COPIES=1"
puts $fp "MATERIALIZED_A_CONCAT_A=0"
puts $fp "CANONICAL_VECTOR_BANKS=8"
puts $fp "PARTIAL_RESULT_BANKS=8"
puts $fp "WINDOW_MODE=$window_mode"
puts $fp "LUT_PRIMITIVES=$lut_count"
puts $fp "DUT_LUT_PRIMITIVES=$dut_lut_count"
puts $fp "FF_PRIMITIVES=$ff_count"
puts $fp "RAMB36E1_COUNT=$ramb36_count"
puts $fp "RAMB18E1_COUNT=$ramb18_count"
puts $fp "RAM64X1D_COUNT=$lutram_count"
puts $fp "DSP48_COUNT=$dsp_count"
close $fp
file delete -force $harness
