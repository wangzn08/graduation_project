set script_dir [file dirname [file normalize [info script]]]
set root [file normalize [file join $script_dir ..]]
set reports [file join $root reports]
file mkdir $reports

set harness [file join $reports task7_sparse_mul_synth_top.sv]
set fp [open $harness w]
puts $fp {
module hqc_sparse_mul_b128_l4_synth_top (
    input logic clk, rst_n, start,
    input logic [6:0] weight,
    input logic idx_we,
    input logic [6:0] idx_waddr,
    input logic [14:0] idx_wdata,
    input logic src_we,
    input logic [7:0] src_waddr,
    input logic [127:0] src_wdata,
    input logic result_re,
    input logic [7:0] result_raddr,
    output logic [127:0] result_rdata,
    output logic result_rvalid,
    output logic busy, done
);
    logic idx_re [0:3];
    logic [6:0] idx_addr [0:3];
    logic [14:0] idx_rdata [0:3];
    logic idx_rvalid [0:3];
    logic src_re [0:3];
    logic [7:0] src_addr [0:3];
    wire [127:0] src_rdata [0:3];
    logic src_rvalid [0:3];
    logic acc_re, acc_we;
    logic [7:0] acc_raddr, acc_waddr;
    logic [127:0] acc_wdata, acc_rdata;
    logic acc_rvalid;
    logic result_port_re;
    logic [7:0] result_port_addr;
    wire [127:0] result_port_rdata;
    logic result_port_rvalid;

    genvar idx_lane;
    generate
        for (idx_lane = 0; idx_lane < 4; idx_lane++) begin : g_sparse_index_view
            (* ram_style = "distributed" *) logic [14:0] idx_store [0:74];

            always_ff @(posedge clk) begin
                if (idx_we && idx_waddr < 75)
                    idx_store[idx_waddr] <= idx_wdata;
                if (!rst_n) begin
                    idx_rdata[idx_lane] <= '0;
                    idx_rvalid[idx_lane] <= 1'b0;
                end else begin
                    idx_rvalid[idx_lane] <= idx_re[idx_lane];
                    if (idx_re[idx_lane])
                        idx_rdata[idx_lane] <= idx_store[idx_addr[idx_lane]];
                end
            end
        end
    endgenerate

    genvar g;
    generate
        for (g = 0; g < 4; g++) begin : g_dense_read_view
            hqc_vec128_bram u_dense_operand (
                .clk, .rst(!rst_n), .we(src_we), .waddr(src_waddr), .wdata(src_wdata),
                .re(src_re[g]), .raddr(src_addr[g]), .rdata(src_rdata[g]),
                .rvalid(src_rvalid[g])
            );
        end
    endgenerate

    assign result_port_re = busy ? acc_re : result_re;
    assign result_port_addr = busy ? acc_raddr : result_raddr;
    assign acc_rdata = result_port_rdata;
    assign acc_rvalid = busy && result_port_rvalid;
    assign result_rdata = result_port_rdata;
    assign result_rvalid = !busy && result_port_rvalid;

    hqc_vec128_bram u_result (
        .clk, .rst(!rst_n), .we(acc_we), .waddr(acc_waddr), .wdata(acc_wdata),
        .re(result_port_re), .raddr(result_port_addr),
        .rdata(result_port_rdata), .rvalid(result_port_rvalid)
    );

    hqc_sparse_mul_b128_l4 u_dut (
        .clk, .rst_n, .start, .weight,
        .idx_re, .idx_addr, .idx_rdata, .idx_rvalid,
        .src_re, .src_addr, .src_rdata, .src_rvalid,
        .acc_re, .acc_we, .acc_raddr, .acc_waddr, .acc_wdata,
        .acc_rdata, .acc_rvalid, .busy, .done
    );
endmodule
}
close $fp

read_verilog -sv [file join $root src rtl mem hqc_vec128_bram.sv]
read_verilog -sv [file join $root src rtl core hqc_sparse_mul_b128_l4.sv]
read_verilog -sv $harness
synth_design -top hqc_sparse_mul_b128_l4_synth_top \
    -part xc7a200tfbg484-3 -mode out_of_context \
    -flatten_hierarchy rebuilt -max_dsp 0
create_clock -name clk -period 6.667 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]

set utilization_path [file join $reports task7_sparse_mul_utilization.rpt]
report_utilization -hierarchical -file $utilization_path
report_ram_utilization -file [file join $reports task7_sparse_mul_ram.rpt]

set fp [open $utilization_path r]
set utilization_text [read $fp]
close $fp
set harness_total_luts ""
set dut_total_luts ""
foreach line [split $utilization_text "\n"] {
    if {[regexp {^\|\s*hqc_sparse_mul_b128_l4_synth_top\s*\|\s*\(top\)\s*\|\s*([0-9]+)\s*\|} $line -> total_luts]} {
        set harness_total_luts $total_luts
    }
    if {[regexp {^\|\s*u_dut\s*\|\s*hqc_sparse_mul_b128_l4\s*\|\s*([0-9]+)\s*\|} $line -> total_luts]} {
        set dut_total_luts $total_luts
    }
}
if {$harness_total_luts eq "" || $dut_total_luts eq ""} {
    error "Could not parse hierarchical Total LUTs from report_utilization output"
}

set dsp [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]
set luts [get_cells -quiet -hierarchical -filter {REF_NAME =~ LUT*}]
set dut_luts [get_cells -quiet -hierarchical -filter {NAME =~ u_dut/* && REF_NAME =~ LUT*}]
set ramb18 [get_cells -quiet -hierarchical -filter {REF_NAME == RAMB18E1}]
set ramb36 [get_cells -quiet -hierarchical -filter {REF_NAME == RAMB36E1}]
set ram64m [get_cells -quiet -hierarchical -filter {REF_NAME == RAM64M}]
set dsp_count [llength $dsp]
set lut_count [llength $luts]
set dut_lut_count [llength $dut_luts]
set ramb18_count [llength $ramb18]
set ramb36_count [llength $ramb36]
set ram64m_count [llength $ram64m]
if {$dsp_count != 0} { error "Sparse multiplier uses DSP resources" }
if {$ramb36_count != 10 || $ramb18_count != 0} {
    error "Expected four dense read images plus one result, each as two RAMB36E1"
}
if {$ram64m_count != 40} {
    error "Expected four loadable 75x15 sparse-index read images in distributed RAM"
}

opt_design
place_design -directive ExtraNetDelay_high
phys_opt_design -directive AggressiveExplore
route_design -directive AggressiveExplore
report_timing_summary -delay_type min_max -max_paths 10 \
    -file [file join $reports task7_sparse_mul_timing.rpt]

set timing_path [get_timing_paths -quiet -delay_type max -max_paths 1]
if {[llength $timing_path] == 0} { error "No setup timing path found" }
set wns [get_property SLACK $timing_path]
if {$wns < 0.0} { error "Sparse multiplier misses 6.667 ns timing: WNS=$wns" }

set fp [open [file join $reports task7_sparse_mul_gate.txt] w]
puts $fp "LOGICAL_DENSE_OPERAND=139x128 (4 physical read views)"
puts $fp "LOGICAL_SPARSE_INDEX=75x15 (4 physical read views, loadable)"
puts $fp "LOGICAL_RESULT_RAM=139x128 (independent read/write addresses)"
puts $fp "RAMB36E1_COUNT=$ramb36_count"
puts $fp "RAMB18E1_COUNT=$ramb18_count"
puts $fp "INDEX_RAM64M_MACRO_COUNT=$ram64m_count"
puts $fp "VIVADO_HIER_TOTAL_LUTS_HARNESS=$harness_total_luts"
puts $fp "VIVADO_HIER_TOTAL_LUTS_DUT=$dut_total_luts"
puts $fp "RAW_LUT_PRIMITIVE_COUNT_HARNESS=$lut_count"
puts $fp "RAW_LUT_PRIMITIVE_COUNT_DUT=$dut_lut_count"
puts $fp "DSP48_COUNT=$dsp_count"
puts $fp "ROUTED_WNS_NS=$wns"
puts $fp "CLOCK_PERIOD_NS=6.667"
close $fp
file delete -force $harness
