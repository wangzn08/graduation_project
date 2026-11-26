// Independent sixteen-anchor conversion. Caller supplies the shared four GF units.
// Stores only h(a_16)..h(a_45), not the unused coefficients of h(x).
module hqc_wb_anchor_aligned #(
    parameter MATRIX_FILE="",
    parameter METADATA_FILE=""
) (
    input logic clk,rst_n,start,
    input logic [7:0] in_symbol,
    input wire [7:0] inverse_weight,
    input logic in_valid,
    output wire in_ready,busy,
    output logic done,
    output wire [31:0] mul_a,mul_b,
    input wire [31:0] mul_product,
    input logic read_valid,
    input logic [4:0] read_base,
    output wire read_ready,
    output logic read_done,
    output wire [31:0] read_data
);
    typedef enum logic [1:0] {IDLE,PRIME,MAC,DRAIN} state_t;
    state_t state;
    logic active_q,finished_q;
    logic [3:0] anchor_q;
    logic [2:0] group_q;
    logic [7:0] scaled_q;
`ifdef HQC_DECODE_ANCHOR_BRAM
    (* rom_style="block" *) logic [31:0] matrix [0:127];
`else
    (* rom_style="distributed" *) logic [31:0] matrix [0:127];
`endif
    logic [31:0] matrix_q;
    logic write_valid_q;
    logic [2:0] write_row_q;
    logic [31:0] write_data_q;
    wire [7:0] bank_data [0:3];
    wire [7:0] memory_data [0:3];
    logic [1:0] read_offset_q;
    logic [3:0] read_mask_q;
    wire accept=in_valid && in_ready;
    wire reading=read_valid && read_ready;
    wire matrix_re=state==PRIME || (state==MAC && group_q<7);
    wire [6:0] matrix_address={anchor_q,state==PRIME ? 3'd0 : 3'(group_q+1'b1)};
    assign in_ready=state==IDLE && active_q && !start;
    assign busy=state!=IDLE;
    assign read_ready=state==IDLE && finished_q && !start;
    initial begin
        $readmemh(MATRIX_FILE,matrix);
    end
    for(genvar bank=0;bank<4;bank++) begin : g_bank
        (* ram_style="distributed" *) logic [7:0] values [0:7];
        logic [7:0] read_q;
        wire [1:0] read_delta=2'(bank)-read_base[1:0];
        wire [5:0] logical_index={1'b0,read_base}+{4'b0,read_delta};
        wire value_re=(state==PRIME && anchor_q!=0) ||
            (state==MAC && group_q<7 && anchor_q!=0) || (reading && logical_index<30);
        wire [2:0] value_address=state==PRIME ? 3'd0 :
            (state==MAC ? group_q+1'b1 : logical_index[4:2]);
        wire [1:0] selected_bank=reading ? read_base[1:0]+2'(bank):2'(bank);
        wire computing_read=((state==PRIME || (state==MAC && group_q<7)) && anchor_q!=0);
        assign memory_data[bank]=values[value_address];
        assign bank_data[bank]=read_q;
        assign mul_a[8*bank +:8]=state==IDLE ? (bank==0 ? in_symbol : 8'd0) :
                                  (state==MAC ? scaled_q : 8'd0);
        assign mul_b[8*bank +:8]=state==IDLE ? (bank==0 ? inverse_weight : 8'd0) :
                                  (state==MAC ? matrix_q[8*bank +:8] : 8'd0);
        always_ff @(posedge clk) begin
            if(computing_read || reading) read_q<=memory_data[selected_bank];
            if(write_valid_q) values[write_row_q]<=write_data_q[8*bank +:8];
        end
    end
    for(genvar lane=0;lane<4;lane++) begin : g_read_output
        wire [1:0] bank=read_offset_q+2'(lane);
        assign read_data[8*lane +:8]=read_mask_q[lane] ? bank_data[lane] : 8'd0;
    end
`ifdef HQC_DECODE_GF_FULL_CYCLE
    // The MAC now consumes the old matrix row on the same rising edge
    // that installs the next row.
    always_ff @(posedge clk) begin
`else
    always_ff @(negedge clk) begin
`endif
        if(matrix_re) matrix_q<=matrix[matrix_address];
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state<=IDLE; active_q<=0; finished_q<=0; anchor_q<=0;
            write_valid_q<=0; done<=0; read_done<=0; read_mask_q<=0;
        end else begin
            write_valid_q<=0; done<=0; read_done<=reading;
            if(reading) begin
                read_offset_q<=read_base[1:0];
                for(int lane=0;lane<4;lane++) read_mask_q[lane]<=int'(read_base)+lane<30;
            end
            if(start && state==IDLE) begin
                active_q<=1; finished_q<=0; anchor_q<=0;
            end else case(state)
                IDLE: if(accept) begin scaled_q<=mul_product[7:0]; group_q<=0; state<=PRIME; end
                PRIME: state<=MAC;
                MAC: begin
                    write_valid_q<=1; write_row_q<=group_q;
                    for(int bank=0;bank<4;bank++)
                        write_data_q[8*bank +:8]<=mul_product[8*bank +:8]^
                            (anchor_q!=0 ? bank_data[bank] : 8'd0);
                    if(group_q==7) state<=DRAIN; else group_q<=group_q+1'b1;
                end
                DRAIN: begin
                    state<=IDLE;
                    if(anchor_q==15) begin active_q<=0; finished_q<=1; done<=1; end
                    else anchor_q<=anchor_q+1'b1;
                end
                default: state<=IDLE;
            endcase
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n && start)
        assert(state==IDLE) else $fatal(1,"anchor start while busy");
`endif
endmodule
