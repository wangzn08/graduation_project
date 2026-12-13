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
    genvar bank;
    generate
        for (bank = 0; bank < BANKS; bank++) begin : g_read_data
            // The caller copies aligned groups of four. Each bank has exactly
            // one physical writer, lane bank%4; bit 2 selects its bank pair.
            localparam int WR_LANE = bank % 4;
            (* ram_style = "distributed" *) logic [DATA_W-1:0] mem [0:DEPTH-1];
            logic [DEPTH-1:0] valid_rows;
            logic [DATA_W-1:0] rd_data_q;
            wire write_en = !rst && wr_valid[WR_LANE] &&
                wr_addr[WR_LANE] < BANKS*DEPTH &&
                wr_addr[WR_LANE][2:0] == 3'(bank);

            assign rd_data[bank] = rd_data_q;
            always_ff @(posedge clk) begin
                if (write_en)
                    mem[wr_addr[WR_LANE][6:3]] <= wr_data[WR_LANE];
                if (!rst && rd_en)
                    rd_data_q <= (rd_group < DEPTH && valid_rows[rd_group]) ?
                        mem[rd_group] : '0;
            end
            always_ff @(posedge clk) begin
                if (rst) valid_rows <= '0;
                else if (write_en) valid_rows[wr_addr[WR_LANE][6:3]] <= 1'b1;
            end
        end
    endgenerate

    always_ff @(posedge clk) begin
        if (rst) begin
            rd_valid <= '0;
        end else begin
            rd_valid <= rd_en ? {BANKS{1'b1}} : '0;

`ifndef SYNTHESIS
            for (int lane = 0; lane < 4; lane++) begin
                if (wr_valid[lane])
                    assert (wr_addr[lane][1:0] == 2'(lane))
                        else $fatal(1, "index copy violates fixed write-lane ownership");
            end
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
