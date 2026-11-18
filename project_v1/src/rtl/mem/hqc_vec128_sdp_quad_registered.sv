// Eight logical multiplier reads, four physical SDP banks, four fast phases.
// Request snapshot at +3/8 core period; next-phase bank-local address FFs.
// Read/write addresses, write mask and write data are registered before BRAM.
module hqc_vec128_sdp_bridge(
    input logic clk,clk_fast,rst,rst_fast,clk_snapshot,clk_return_lo,
    input logic [7:0] mul_re,
    input wire [7:0] mul_row[0:7],
    output logic [7:0] mul_valid,
    output logic [127:0] mul_data[0:7],
    input logic scalar_re,scalar_we,
    input logic [2:0] scalar_bank,
    input logic [7:0] scalar_row,
    input logic [127:0] scalar_wdata,
    output logic scalar_valid,
    output logic [127:0] scalar_data,
    input logic aux_re,
    input logic [2:0] aux_bank,
    input logic [7:0] aux_row,
    output logic aux_valid,
    output logic [127:0] aux_data
);
    typedef struct packed {logic re; logic [2:0] bank; logic [7:0] row;} request_t;
    request_t scalar_core_q,aux_core_q,scalar_fast_q,aux_fast_q;
    logic [7:0] mul_core_q,mul_fast_q,mul_delay_q[0:2];
    logic [7:0] row_core_q[0:7],row_fast_q[0:7],read_row[0:3];
    logic we_core_q,we_fast_q;
    logic [127:0] wdata_core_q,wdata_fast_q;
    wire [127:0] raw[0:3];
    logic [127:0] mul_cache_q[0:7],scalar_cache_q,aux_cache_q;
    logic [127:0] mul_return_q[0:7],scalar_return_q,aux_return_q;
    logic [2:0] scalar_delay_q,aux_delay_q;
    logic [1:0] phase_q,tag0_q,tag1_q;
    logic [3:0] issue_mask,valid0_q,valid1_q;
    logic [7:0] read_row_q[0:3],write_row_q;
    logic [3:0] issue_mask_q,write_mask_q;
    logic [1:0] issue_tag_q;
    wire [1:0] next_phase=phase_q+2'd1;
    logic [127:0] write_data_q;
    always_comb begin
        issue_mask=0;
        case(next_phase)
            0: for(int b=0;b<4;b++) issue_mask[b]=scalar_fast_q.re && scalar_fast_q.bank==b;
            1: issue_mask=mul_fast_q[3:0];
            2: issue_mask=mul_fast_q[7:4];
            3: for(int b=0;b<4;b++) issue_mask[b]=aux_fast_q.re && aux_fast_q.bank==b;
        endcase
        for(int b=0;b<4;b++) case(next_phase)
            0: read_row[b]=scalar_fast_q.row;
            1: read_row[b]=row_fast_q[b];
            2: read_row[b]=row_fast_q[b+4];
            3: read_row[b]=aux_fast_q.row;
        endcase
    end
    always_ff @(posedge clk) begin
        scalar_core_q<={!rst && scalar_re,scalar_bank,scalar_row};
        aux_core_q<={!rst && aux_re,aux_bank,aux_row};
        mul_core_q<=rst ? 8'd0:mul_re;
        we_core_q<=!rst && scalar_we;
        if(scalar_we) wdata_core_q<=scalar_wdata;
        for(int b=0;b<8;b++) begin
            if(mul_re[b]) row_core_q[b]<=mul_row[b];
            mul_data[b]<=mul_return_q[b];
        end
        mul_delay_q[0]<=rst ? 8'd0:mul_re;
        mul_delay_q[1]<=rst ? 8'd0:mul_delay_q[0];
        mul_delay_q[2]<=rst ? 8'd0:mul_delay_q[1];
        mul_valid<=rst ? 8'd0:mul_delay_q[2];
        scalar_delay_q<=rst ? 3'd0:{scalar_delay_q[1:0],scalar_re};
        aux_delay_q<=rst ? 3'd0:{aux_delay_q[1:0],aux_re};
        scalar_valid<=!rst && scalar_delay_q[2];
        aux_valid<=!rst && aux_delay_q[2];
        scalar_data<=scalar_return_q;
        aux_data<=aux_return_q;
    end
    // Dedicated related clocks expose the real request/return phase budgets
    // to STA; no broad false-path or multicycle exception is needed.
    always_ff @(posedge clk_return_lo) begin
        mul_fast_q<=rst_fast ? 8'd0:mul_core_q;
        scalar_fast_q<=rst_fast ? '0:scalar_core_q;
        aux_fast_q<=rst_fast ? '0:aux_core_q;
        we_fast_q<=!rst_fast && we_core_q;
        wdata_fast_q<=wdata_core_q;
        for(int b=0;b<8;b++) row_fast_q[b]<=row_core_q[b];
    end
    always_ff @(posedge clk_snapshot) begin
        for(int b=4;b<8;b++) mul_return_q[b]<=mul_cache_q[b];
        aux_return_q<=aux_cache_q;
    end
    always_ff @(posedge clk_return_lo) begin
        for(int b=0;b<4;b++) mul_return_q[b]<=mul_cache_q[b];
        scalar_return_q<=scalar_cache_q;
    end
    always_ff @(posedge clk_fast) begin
        if(rst_fast) begin
            phase_q<=0;valid0_q<=0;valid1_q<=0;
            issue_mask_q<=0;write_mask_q<=0;
        end else begin
            phase_q<=phase_q+1'b1;
            issue_mask_q<=issue_mask;
            issue_tag_q<=next_phase;
            for(int b=0;b<4;b++) begin
                read_row_q[b]<=read_row[b];
                write_mask_q[b]<=next_phase==0 && we_fast_q && scalar_fast_q.bank==b;
            end
            if(next_phase==0) begin
                write_row_q<=scalar_fast_q.row;
                write_data_q<=wdata_fast_q;
            end
            valid0_q<=issue_mask_q;valid1_q<=valid0_q;
            tag0_q<=issue_tag_q;tag1_q<=tag0_q;
            for(int b=0;b<4;b++) begin
                if(valid1_q[b]) case(tag1_q)
                    0: scalar_cache_q<=raw[b];
                    1: mul_cache_q[b]<=raw[b];
                    2: mul_cache_q[b+4]<=raw[b];
                    3: aux_cache_q<=raw[b];
                endcase
            end
        end
    end
    for(genvar b=0;b<4;b++) begin : g_bank
        xpm_memory_sdpram #(
            .ADDR_WIDTH_A(8),.ADDR_WIDTH_B(8),.BYTE_WRITE_WIDTH_A(128),
            .CLOCKING_MODE("common_clock"),.ECC_MODE("no_ecc"),
            .MEMORY_INIT_FILE("none"),.MEMORY_INIT_PARAM("0"),
            .MEMORY_PRIMITIVE("block"),.MEMORY_SIZE(256*128),
            .READ_DATA_WIDTH_B(128),.READ_LATENCY_B(2),
            .WRITE_DATA_WIDTH_A(128),.WRITE_MODE_B("read_first"),.USE_MEM_INIT(0)
        ) u_ram(
            .clka(clk_fast),.clkb(clk_fast),.ena(1'b1),
            .wea(write_mask_q[b]),
            .addra(write_row_q),.dina(write_data_q),
            .enb(1'b1),.addrb(read_row_q[b]),.doutb(raw[b]),.rstb(1'b0),
            .regceb(1'b1),.sleep(1'b0),.injectsbiterra(1'b0),.injectdbiterra(1'b0),
            .sbiterrb(),.dbiterrb()
        );
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(!rst && !rst_fast) begin
        assert(phase_q==2) else $fatal(1,"quad return phase misaligned");
        assert(!(aux_re && |mul_re)) else $fatal(1,"quad auxiliary/multiplier ownership collision");
        assert(scalar_bank<4 && aux_bank<4) else $fatal(1,"quad physical bank out of range");
    end
`endif
endmodule
