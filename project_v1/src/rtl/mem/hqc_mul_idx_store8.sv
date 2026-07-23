module hqc_mul_idx_store8 #(
    parameter int DATA_W = 15,
    parameter int BANKS = 8,
    parameter int DEPTH = 10
) (
    input  logic clk,
    input  logic rst,
    input  logic [3:0] wr_valid,
    input  wire [6:0] wr_addr [0:3],
    input  wire [DATA_W-1:0] wr_data [0:3],
    input  logic rd_en,
    input  logic [3:0] rd_group,
    output wire [DATA_W-1:0] rd_data [0:BANKS-1],
    output logic [BANKS-1:0] rd_valid
);
    (* ram_style = "distributed" *)
    logic [DATA_W-1:0] mem [0:BANKS-1][0:DEPTH-1];
    logic [DEPTH-1:0] valid_rows [0:BANKS-1];
    logic [DATA_W-1:0] rd_data_q [0:BANKS-1];

    genvar bank;
    generate
        for (bank = 0; bank < BANKS; bank++) begin : g_read_data
            assign rd_data[bank] = rd_data_q[bank];
        end
    endgenerate

    always_ff @(posedge clk) begin
        if (rst) begin
            rd_valid <= '0;
            for (int bank_idx = 0; bank_idx < BANKS; bank_idx++)
                valid_rows[bank_idx] <= '0;
        end else begin
            rd_valid <= rd_en ? {BANKS{1'b1}} : '0;

            if (rd_en) begin
                for (int bank_idx = 0; bank_idx < BANKS; bank_idx++) begin
                    if ((rd_group < DEPTH) &&
                        valid_rows[bank_idx][rd_group])
                        rd_data_q[bank_idx] <= mem[bank_idx][rd_group];
                    else
                        rd_data_q[bank_idx] <= '0;
                end
            end

            for (int lane = 0; lane < 4; lane++) begin
                if (wr_valid[lane] && (wr_addr[lane] < BANKS*DEPTH)) begin
                    mem[wr_addr[lane][2:0]][wr_addr[lane][6:3]]
                        <= wr_data[lane];
                    valid_rows[wr_addr[lane][2:0]][wr_addr[lane][6:3]]
                        <= 1'b1;
                end
            end

`ifndef SYNTHESIS
            for (int left = 0; left < 4; left++) begin
                for (int right = left + 1; right < 4; right++) begin
                    if (wr_valid[left] && wr_valid[right] &&
                        (wr_addr[left][2:0] == wr_addr[right][2:0]))
                        $error("hqc_mul_idx_store8 write-bank collision");
                end
            end
`endif
        end
    end

    initial begin
        if (BANKS != 8 || DEPTH != 10)
            $error("hqc_mul_idx_store8 requires eight 10-entry banks");
    end
endmodule
