// One synchronous 128-bit SDP store, normally one dense polynomial.
module hqc_vec128_bram #(
    parameter bit MASK_LAST = 1'b1,
    parameter int WORDS = 139,
    parameter int AW = $clog2(WORDS)
) (
    input  logic         clk,
    input  logic         rst,
    input  logic         we,
    input  logic [AW-1:0] waddr,
    input  logic [127:0] wdata,
    input  logic         re,
    input  logic [AW-1:0] raddr,
    output logic [127:0] rdata,
    output logic         rvalid
);
    (* ram_style = "block" *) logic [127:0] mem [0:WORDS-1];

    always_ff @(posedge clk) begin
        if (rst) begin
            rdata  <= '0;
            rvalid <= 1'b0;
        end else begin
            if (we && (waddr < WORDS)) begin
                if (MASK_LAST && waddr == WORDS-1)
                    mem[waddr] <= {123'b0, wdata[4:0]};
                else
                    mem[waddr] <= wdata;
            end
            if (re && (raddr < WORDS)) begin
                rdata  <= mem[raddr];
                rvalid <= 1'b1;
            end else begin
                rvalid <= 1'b0;
            end
`ifndef SYNTHESIS
            assert (!(we && (waddr >= WORDS))) else $error("hqc_vec128_bram write address out of range");
            assert (!(re && (raddr >= WORDS))) else $error("hqc_vec128_bram read address out of range");
`endif
        end
    end
endmodule
