// Shared SHA3/SHAKE sponge backed directly by the narrow Keccak lane RAM.
// No 1600-bit state bus or duplicate state register exists in this module.
module hqc_sponge #(
    parameter int MAX_MSG_LANES = 640
) (
    input  logic clk, rst_n, start,
    input  logic [2:0] domain,
    input  logic [15:0] msg_len_bytes,
    input  logic msg_synced,
    output logic [$clog2(MAX_MSG_LANES)-1:0] msg_rd_addr,
    input  logic [63:0] msg_rd_lane,
    output logic sq_valid,
    output logic [63:0] sq_lane,
    input  logic sq_next,
    output logic busy, done
);
    localparam logic [2:0] D_I=3'd0, D_G=3'd2, D_SHAKE=3'd4;

    function automatic [4:0] lpb_of(input logic [2:0] d);
        lpb_of = (d==D_I || d==D_G) ? 5'd9 : 5'd17;
    endfunction
    function automatic [7:0] pad_of(input logic [2:0] d);
        pad_of = (d==D_SHAKE) ? 8'h1f : 8'h06;
    endfunction
    function automatic [63:0] lowmask(input logic [2:0] nb);
        lowmask = (nb==0) ? 64'd0 : ((64'd1 << (8*nb))-1'b1);
    endfunction

    logic k_load_we, k_start, k_busy, k_done;
    logic [4:0] k_load_addr, k_read_addr;
    logic [63:0] k_load_data, k_read_data;
    hqc_keccak_stream_core u_kec (
        .clk, .rst_n, .load_we(k_load_we), .load_addr(k_load_addr),
        .load_data(k_load_data), .start(k_start), .read_addr(k_read_addr),
        .read_data(k_read_data), .busy(k_busy), .done(k_done));

    logic [4:0] lpb, lb, sq_idx, clear_idx;
    logic [7:0] fips_pad;
    logic [15:0] pad_lane;
    logic [2:0] pad_byte;
    logic [$clog2(MAX_MSG_LANES)-1:0] li;
    logic fin_blk;

    typedef enum logic [3:0] {
        SP_IDLE, SP_CLEAR, SP_ABS_REQ, SP_ABS_WRITE, SP_PERM,
        SP_SQ_REQ, SP_SQ_VALID, SP_SQPERM
    } st_t;
    st_t st;

    logic [63:0] lane_in;
    logic pad_in_blk;
    always_comb begin
        if (li < pad_lane) lane_in = msg_rd_lane;
        else if (li == pad_lane[$bits(li)-1:0])
            lane_in = (msg_rd_lane & lowmask(pad_byte)) ^
                      ({56'd0,fips_pad} << (8*pad_byte));
        else lane_in = 64'd0;
        pad_in_blk = ((li-{{($bits(li)-5){1'b0}},lb}) <= pad_lane[$bits(li)-1:0]) &&
                     (pad_lane[$bits(li)-1:0] <= li);
        if ((lb == lpb-1'b1) && pad_in_blk)
            lane_in[63:56] = lane_in[63:56] ^ 8'h80;
    end

    assign msg_rd_addr = li;
    assign busy = (st != SP_IDLE);
    assign done = (st == SP_SQ_REQ) || (st == SP_SQ_VALID) || (st == SP_SQPERM);
    assign sq_valid = (st == SP_SQ_VALID);
    assign sq_lane = k_read_data;

    always_comb begin
        k_load_we = 1'b0;
        k_load_addr = '0;
        k_load_data = '0;
        k_read_addr = '0;
        case (st)
            SP_CLEAR: begin
                k_load_we = 1'b1;
                k_load_addr = clear_idx;
            end
            SP_ABS_REQ: k_read_addr = lb;
            SP_ABS_WRITE: begin
                k_load_we = 1'b1;
                k_load_addr = lb;
                k_load_data = k_read_data ^ lane_in;
            end
            SP_SQ_REQ, SP_SQ_VALID: k_read_addr = sq_idx;
            default: ;
        endcase
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st <= SP_IDLE;
            k_start <= 1'b0;
            clear_idx <= '0;
        end else begin
            k_start <= 1'b0;
            if (start) begin
                lpb <= lpb_of(domain);
                fips_pad <= pad_of(domain);
                pad_lane <= msg_len_bytes >> 3;
                pad_byte <= msg_len_bytes[2:0];
                clear_idx <= '0;
                li <= '0;
                lb <= '0;
                fin_blk <= 1'b0;
                st <= SP_CLEAR;
            end else unique case (st)
                SP_IDLE: ;
                SP_CLEAR: begin
                    if (clear_idx == 5'd24) begin
                        clear_idx <= '0;
                        st <= SP_ABS_REQ;
                    end else clear_idx <= clear_idx + 1'b1;
                end
                SP_ABS_REQ: st <= SP_ABS_WRITE;
                SP_ABS_WRITE: begin
                    li <= li + 1'b1;
                    if (lb == lpb-1'b1) begin
                        lb <= '0;
                        fin_blk <= pad_in_blk;
                        k_start <= 1'b1;
                        st <= SP_PERM;
                    end else begin
                        lb <= lb + 1'b1;
                        st <= SP_ABS_REQ;
                    end
                end
                SP_PERM: if (k_done) begin
                    if (fin_blk) begin sq_idx <= '0; st <= SP_SQ_REQ; end
                    else st <= SP_ABS_REQ;
                end
                SP_SQ_REQ: st <= SP_SQ_VALID;
                SP_SQ_VALID: if (sq_next) begin
                    if (sq_idx == lpb-1'b1) begin
                        k_start <= 1'b1;
                        st <= SP_SQPERM;
                    end else begin
                        sq_idx <= sq_idx + 1'b1;
                        st <= SP_SQ_REQ;
                    end
                end
                SP_SQPERM: if (k_done) begin sq_idx <= '0; st <= SP_SQ_REQ; end
                default: st <= SP_IDLE;
            endcase
        end
    end

    // The narrow absorb pipeline naturally waits one cycle for every message
    // lane, so combinational and synchronous sources use the same schedule.
    logic unused_msg_synced;
    assign unused_msg_synced = msg_synced;
endmodule
