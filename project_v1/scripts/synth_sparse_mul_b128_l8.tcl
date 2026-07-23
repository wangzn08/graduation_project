set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports]
file mkdir $reports

set harness [file join $reports l8_sparse_mul_synth_top.sv]
set fp [open $harness w]
puts $fp {
module hqc_sparse_mul_b128_l8_synth_top (
    input logic clk,
    input logic rst_n,
    input logic load_idx,
    input logic [6:0] idx_addr,
    input logic [14:0] idx_data,
    input logic load_src,
    input logic [7:0] src_addr,
    input logic [127:0] src_data,
    input logic prepare,
    input logic start,
    input logic [6:0] weight,
    output logic busy,
    output logic done,
    output logic [127:0] result_data
);
    logic [127:0] source_rdata;
    logic source_rvalid;
    logic source_re;
    logic [7:0] source_raddr;
    logic prepare_busy;
    logic prepare_done;
    logic [7:0] operand_re;
    logic [5:0] operand_row [0:7];
    wire [127:0] operand_rdata [0:7];
    logic [7:0] operand_rvalid;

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

    hqc_vec128_bram u_source (
        .clk, .rst(!rst_n),
        .we(load_src), .waddr(src_addr), .wdata(src_data),
        .re(source_re), .raddr(source_raddr),
        .rdata(source_rdata), .rvalid(source_rvalid)
    );

    hqc_mul_operand_banked8 u_operand (
        .clk, .rst(!rst_n),
        .prepare_start(prepare), .prepare_busy(prepare_busy),
        .prepare_done(prepare_done),
        .src_re(source_re), .src_addr(source_raddr),
        .src_rdata(source_rdata), .src_rvalid(source_rvalid),
        .bank_re(operand_re), .bank_row(operand_row),
        .bank_rdata(operand_rdata), .bank_rvalid(operand_rvalid)
    );

    hqc_mul_idx_store8 u_indices (
        .clk, .rst(!rst_n),
        .wr_valid(idx_wr_valid), .wr_addr(idx_wr_addr),
        .wr_data(idx_wr_data),
        .rd_en(idx_re), .rd_group(idx_group),
        .rd_data(idx_rdata), .rd_valid(idx_rvalid)
    );

    hqc_sparse_mul_b128_l8 u_dut (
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

read_verilog -sv [file join $root src rtl mem hqc_vec128_bram.sv]
read_verilog -sv [file join $root src rtl mem hqc_mul_operand_banked8.sv]
read_verilog -sv [file join $root src rtl mem hqc_mul_idx_store8.sv]
read_verilog -sv [file join $root src rtl core hqc_sparse_mul_b128_l8.sv]
read_verilog -sv $harness

synth_design -top hqc_sparse_mul_b128_l8_synth_top \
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
set ff_count [llength [get_cells -quiet -hierarchical \
    -filter {REF_NAME =~ FD*}]]
set ramb18_count [llength [get_cells -quiet -hierarchical \
    -filter {REF_NAME == RAMB18E1}]]
set ramb36_count [llength [get_cells -quiet -hierarchical \
    -filter {REF_NAME == RAMB36E1}]]

if {$dsp_count != 0} { error "L8 multiplier uses DSP resources" }
if {$ramb36_count != 36 || $ramb18_count != 0} {
    error "L8 OOC BRAM structure changed: expected 36 RAMB36E1 and 0 RAMB18E1"
}

set old_l4 [get_cells -quiet -hierarchical -filter {REF_NAME =~ *l4*}]
set old_images [get_cells -quiet -hierarchical -filter {NAME =~ *g_mul_image*}]
if {[llength $old_l4] != 0 || [llength $old_images] != 0} {
    error "Legacy L4 multiplier or operand images remain in the OOC hierarchy"
}

set fp [open [file join $reports l8_sparse_mul_gate.txt] w]
puts $fp "ARCHITECTURE=L8_CONTINUOUS_A_CONCAT_A_FIXED_NEIGHBOR_BANKS"
puts $fp "LOGICAL_OPERAND_COPIES=1"
puts $fp "OPERAND_BANKS=8"
puts $fp "PARTIAL_RESULT_BANKS=8"
puts $fp "LUT_PRIMITIVES=$lut_count"
puts $fp "FF_PRIMITIVES=$ff_count"
puts $fp "RAMB36E1_COUNT=$ramb36_count"
puts $fp "RAMB18E1_COUNT=$ramb18_count"
puts $fp "DSP48_COUNT=$dsp_count"
close $fp
file delete -force $harness
