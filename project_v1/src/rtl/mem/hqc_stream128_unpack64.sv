// Splits 128-bit vector words into semantic 64-bit beats with backpressure.
module hqc_stream128_unpack64 #(
    parameter int OBJECT_BYTES = 2209
) (
    input  logic         clk,
    input  logic         rst,
    input  logic         in_valid,
    output logic         in_ready,
    input  logic [127:0] in_data,
    input  logic [15:0]  in_keep,
    input  logic         in_last,
    output logic         out_valid,
    input  logic         out_ready,
    output logic [63:0]  out_data,
    output logic [7:0]   out_keep,
    output logic         out_last
);
    logic        holding;
    logic [127:0] data_q;
    logic [15:0]  keep_q;
    logic         last_q;
    logic         high_half;

    assign in_ready = !holding;
    assign out_valid = holding;
    assign out_data  = high_half ? data_q[127:64] : data_q[63:0];
    assign out_keep  = high_half ? keep_q[15:8] : keep_q[7:0];
    assign out_last  = high_half ? last_q : (last_q && (keep_q[15:8] == 8'b0));

    always_ff @(posedge clk) begin
        if (rst) begin
            holding   <= 1'b0;
            data_q    <= '0;
            keep_q    <= '0;
            last_q    <= 1'b0;
            high_half <= 1'b0;
        end else begin
            if (in_valid && in_ready) begin
                holding   <= 1'b1;
                data_q    <= in_data;
                keep_q    <= in_keep;
                last_q    <= in_last;
                high_half <= 1'b0;
            end else if (out_valid && out_ready) begin
                if (!high_half && (keep_q[15:8] != 8'b0)) begin
                    high_half <= 1'b1;
                end else begin
                    holding   <= 1'b0;
                    high_half <= 1'b0;
                end
            end
        end
    end
endmodule
