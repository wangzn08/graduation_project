// -----------------------------------------------------------------------------
// reed_muller_decode : area-first RM(1,7) decoder.
//
// The FHT and argmax are intentionally time-multiplexed. Two 128x16 true-dual-
// port memories ping-pong FHT passes: a source pass performs two synchronous
// reads, then the following cycle writes its sum/difference to the other bank.
// This replaces the 128-way butterfly network and 255-node argmax tree while
// preserving the exact transform, tie rule (lowest index), and output format.
// -----------------------------------------------------------------------------
module reed_muller_decode #(
    parameter int N1     = 46,
    parameter int N2     = 384,
    parameter int MULT   = 3,
    parameter int STREAM = 0
) (
    input  logic              clk,
    input  logic              rst_n,
    input  logic              start,
    input  logic [N1*N2-1:0]  cdw_flat,
    output logic [9:0]        cdw_addr,
    input  logic [63:0]       cdw_word,
    output logic [N1*8-1:0]   msg_flat,
    output logic              busy,
    output logic              done
);
    localparam int NBW = N2 / 64;

    logic [$clog2(N1+1)-1:0] bi;
    logic [3:0] wl;
    logic [N2-1:0] blk;
    logic [N1*8-1:0] msg_r;
    assign msg_flat = msg_r;

    wire [N2-1:0] blk_src = (STREAM != 0) ? blk : cdw_flat[bi*N2 +: N2];
    assign cdw_addr = 10'(bi) * NBW + 10'(wl);

    // Each memory has two independent ports. It is read only while selected as
    // a source, and written only while selected as a destination.
    logic signed [15:0] h0_r0, h0_r1, h1_r0, h1_r1;
    logic [6:0] rd_addr0, rd_addr1;
    logic [6:0] wr_addr0, wr_addr1;
    logic signed [15:0] wr_data0, wr_data1;
    logic wr_h0, wr_h1;

    typedef enum logic [3:0] {
        R_IDLE, R_LOAD, R_INIT, R_FHT_READ, R_FHT_WRITE,
        R_PEAK_READ, R_PEAK_EVAL, R_DONE
    } st_t;
    st_t st;

    logic [5:0] init_i, butterfly_i;
    logic [2:0] pass;
    logic       src_h1;
    logic [6:0] peak_i, best_pos;
    logic [15:0] best_abs;
    logic        best_sgn;

    function automatic logic signed [15:0] expsum(input logic [6:0] p);
        logic [15:0] s;
        begin
            s = '0;
            for (int c = 0; c < MULT; c++)
                s += blk_src[c*128 + p] ? 16'd1 : 16'd0;
            expsum = $signed(s);
        end
    endfunction

    logic signed [15:0] fht_a, fht_b, fht_sum, fht_diff;
    logic signed [15:0] peak_val;
    logic [15:0] peak_abs;
    logic peak_sgn;
    always_comb begin
        rd_addr0 = (st == R_PEAK_READ) ? peak_i : {butterfly_i, 1'b0};
        rd_addr1 = {butterfly_i, 1'b1};
        fht_a = src_h1 ? h1_r0 : h0_r0;
        fht_b = src_h1 ? h1_r1 : h0_r1;
        fht_sum = fht_a + fht_b;
        fht_diff = fht_a - fht_b;
        peak_val = src_h1 ? h1_r0 : h0_r0;
        if (peak_i == 0) peak_val = peak_val - 16'(64*MULT);
        peak_sgn = (peak_val > 0);
        peak_abs = peak_val[15] ? -peak_val : peak_val;

        wr_addr0 = '0;
        wr_addr1 = '0;
        wr_data0 = '0;
        wr_data1 = '0;
        wr_h0 = 1'b0;
        wr_h1 = 1'b0;
        if (st == R_INIT) begin
            wr_addr0 = {1'b0, init_i};
            wr_addr1 = {1'b1, init_i};
            wr_data0 = expsum({1'b0, init_i});
            wr_data1 = expsum({1'b1, init_i});
            wr_h0 = 1'b1;
        end else if (st == R_FHT_WRITE) begin
            wr_addr0 = {1'b0, butterfly_i};
            wr_addr1 = {1'b1, butterfly_i};
            wr_data0 = fht_sum;
            wr_data1 = fht_diff;
            wr_h0 = src_h1;
            wr_h1 = !src_h1;
        end
    end

`ifdef HQC_VIVADO
    // XPM is required here because each selected destination needs two writes
    // per clock, while the other bank uses both ports as synchronous readers.
    xpm_memory_tdpram #(
        .ADDR_WIDTH_A(7), .ADDR_WIDTH_B(7), .AUTO_SLEEP_TIME(0),
        .BYTE_WRITE_WIDTH_A(16), .BYTE_WRITE_WIDTH_B(16),
        .CLOCKING_MODE("common_clock"), .ECC_MODE("no_ecc"),
        .MEMORY_INIT_FILE("none"), .MEMORY_INIT_PARAM("0"),
        .MEMORY_OPTIMIZATION("true"), .MEMORY_PRIMITIVE("block"),
        .MEMORY_SIZE(2048), .READ_DATA_WIDTH_A(16), .READ_DATA_WIDTH_B(16),
        .READ_LATENCY_A(1), .READ_LATENCY_B(1), .READ_RESET_VALUE_A("0"),
        .READ_RESET_VALUE_B("0"), .USE_EMBEDDED_CONSTRAINT(0),
        .USE_MEM_INIT(0), .WAKEUP_TIME("disable_sleep"),
        .WRITE_DATA_WIDTH_A(16), .WRITE_DATA_WIDTH_B(16),
        .WRITE_MODE_A("read_first"), .WRITE_MODE_B("read_first")
    ) u_h0 (
        .clka(clk), .ena(1'b1), .wea(wr_h0),
        .addra(wr_h0 ? wr_addr0 : rd_addr0), .dina(wr_data0),
        .injectsbiterra(1'b0), .injectdbiterra(1'b0), .regcea(1'b1),
        .rsta(1'b0), .douta(h0_r0), .sbiterra(), .dbiterra(),
        .clkb(clk), .enb(1'b1), .web(wr_h0),
        .addrb(wr_h0 ? wr_addr1 : rd_addr1), .dinb(wr_data1),
        .injectsbiterrb(1'b0), .injectdbiterrb(1'b0), .regceb(1'b1),
        .rstb(1'b0), .doutb(h0_r1), .sbiterrb(), .dbiterrb(), .sleep(1'b0)
    );
    xpm_memory_tdpram #(
        .ADDR_WIDTH_A(7), .ADDR_WIDTH_B(7), .AUTO_SLEEP_TIME(0),
        .BYTE_WRITE_WIDTH_A(16), .BYTE_WRITE_WIDTH_B(16),
        .CLOCKING_MODE("common_clock"), .ECC_MODE("no_ecc"),
        .MEMORY_INIT_FILE("none"), .MEMORY_INIT_PARAM("0"),
        .MEMORY_OPTIMIZATION("true"), .MEMORY_PRIMITIVE("block"),
        .MEMORY_SIZE(2048), .READ_DATA_WIDTH_A(16), .READ_DATA_WIDTH_B(16),
        .READ_LATENCY_A(1), .READ_LATENCY_B(1), .READ_RESET_VALUE_A("0"),
        .READ_RESET_VALUE_B("0"), .USE_EMBEDDED_CONSTRAINT(0),
        .USE_MEM_INIT(0), .WAKEUP_TIME("disable_sleep"),
        .WRITE_DATA_WIDTH_A(16), .WRITE_DATA_WIDTH_B(16),
        .WRITE_MODE_A("read_first"), .WRITE_MODE_B("read_first")
    ) u_h1 (
        .clka(clk), .ena(1'b1), .wea(wr_h1),
        .addra(wr_h1 ? wr_addr0 : rd_addr0), .dina(wr_data0),
        .injectsbiterra(1'b0), .injectdbiterra(1'b0), .regcea(1'b1),
        .rsta(1'b0), .douta(h1_r0), .sbiterra(), .dbiterra(),
        .clkb(clk), .enb(1'b1), .web(wr_h1),
        .addrb(wr_h1 ? wr_addr1 : rd_addr1), .dinb(wr_data1),
        .injectsbiterrb(1'b0), .injectdbiterrb(1'b0), .regceb(1'b1),
        .rstb(1'b0), .doutb(h1_r1), .sbiterrb(), .dbiterrb(), .sleep(1'b0)
    );
`else
    (* ram_style = "block" *) logic signed [15:0] h0 [0:127];
    (* ram_style = "block" *) logic signed [15:0] h1 [0:127];
    // Behavioral ModelSim model with the same common-clock read-first timing.
    always_ff @(posedge clk) begin
        if (wr_h0) h0[wr_addr0] <= wr_data0;
        h0_r0 <= h0[rd_addr0];
    end
    always_ff @(posedge clk) begin
        if (wr_h0) h0[wr_addr1] <= wr_data1;
        h0_r1 <= h0[rd_addr1];
    end
    always_ff @(posedge clk) begin
        if (wr_h1) h1[wr_addr0] <= wr_data0;
        h1_r0 <= h1[rd_addr0];
    end
    always_ff @(posedge clk) begin
        if (wr_h1) h1[wr_addr1] <= wr_data1;
        h1_r1 <= h1[rd_addr1];
    end
`endif

    assign busy = (st != R_IDLE) && (st != R_DONE);
    assign done = (st == R_DONE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st <= R_IDLE;
        end else unique case (st)
            R_IDLE: if (start) begin
                bi <= '0;
                wl <= '0;
                init_i <= '0;
                st <= (STREAM != 0) ? R_LOAD : R_INIT;
            end
            R_LOAD: begin
                if (wl != 0) blk[(wl-1)*64 +: 64] <= cdw_word;
                if (wl == NBW[3:0]) st <= R_INIT;
                else wl <= wl + 1'b1;
            end
            R_INIT: begin
                if (init_i == 6'd63) begin
                    init_i <= '0;
                    butterfly_i <= '0;
                    pass <= '0;
                    src_h1 <= 1'b0;
                    st <= R_FHT_READ;
                end else init_i <= init_i + 1'b1;
            end
            R_FHT_READ: st <= R_FHT_WRITE;
            R_FHT_WRITE: begin
                if (butterfly_i == 6'd63) begin
                    butterfly_i <= '0;
                    src_h1 <= !src_h1;
                    if (pass == 3'd6) begin
                        peak_i <= '0;
                        best_abs <= '0;
                        best_pos <= '0;
                        best_sgn <= 1'b0;
                        st <= R_PEAK_READ;
                    end else begin
                        pass <= pass + 1'b1;
                        st <= R_FHT_READ;
                    end
                end else begin
                    butterfly_i <= butterfly_i + 1'b1;
                    st <= R_FHT_READ;
                end
            end
            R_PEAK_READ: st <= R_PEAK_EVAL;
            R_PEAK_EVAL: begin
                if (peak_abs > best_abs) begin
                    best_abs <= peak_abs;
                    best_pos <= peak_i;
                    best_sgn <= peak_sgn;
                end
                if (peak_i == 7'd127) begin
                    if (peak_abs > best_abs)
                        msg_r[8*bi +: 8] <= {peak_sgn, peak_i[6:0]};
                    else
                        msg_r[8*bi +: 8] <= {best_sgn, best_pos[6:0]};
                    if (bi == N1-1) st <= R_DONE;
                    else begin
                        bi <= bi + 1'b1;
                        wl <= '0;
                        init_i <= '0;
                        st <= (STREAM != 0) ? R_LOAD : R_INIT;
                    end
                end else begin
                    peak_i <= peak_i + 1'b1;
                    st <= R_PEAK_READ;
                end
            end
            R_DONE: st <= R_IDLE;
            default: st <= R_IDLE;
        endcase
    end
endmodule
