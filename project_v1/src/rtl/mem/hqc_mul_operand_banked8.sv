module hqc_mul_operand_banked8 #(
    parameter int N = 17669,
    parameter int WORDS = 139,
    parameter int BANKS = 8,
    parameter int BANK_DEPTH = 35
) (
    input  logic clk,
    input  logic rst,
    input  logic prepare_start,
    output logic prepare_busy,
    output logic prepare_done,
    output logic src_re,
    output logic [7:0] src_addr,
    input  logic [127:0] src_rdata,
    input  logic src_rvalid,
    input  logic [BANKS-1:0] bank_re,
    input  wire [5:0] bank_row [0:BANKS-1],
    output wire [127:0] bank_rdata [0:BANKS-1],
    output logic [BANKS-1:0] bank_rvalid
);
    typedef enum logic [2:0] {
        ST_IDLE,
        ST_PASS0,
        ST_PASS1,
        ST_SENTINEL
    } state_e;

    state_e state;
    logic [7:0] request_addr;
    logic [7:0] response_addr;
    logic [127:0] previous_word;
    logic [4:0] final_tail;
    logic cache_we;
    logic [2:0] cache_wbank;
    logic [5:0] cache_wrow;
    logic [127:0] cache_wdata;
    logic [8:0] cache_waddr;

    assign src_re = ((state == ST_PASS0) || (state == ST_PASS1)) &&
                    (request_addr < WORDS);
    assign src_addr = request_addr;
    assign cache_wbank = cache_waddr[2:0];
    assign cache_wrow = cache_waddr[8:3];

    genvar bank;
    generate
        for (bank = 0; bank < BANKS; bank++) begin : g_bank
            (* ram_style = "block" *) logic [127:0] mem [0:BANK_DEPTH-1];
            logic [127:0] rdata_q;

            assign bank_rdata[bank] = rdata_q;

            always_ff @(posedge clk) begin
                if (cache_we && (cache_wbank == bank[2:0]))
                    mem[cache_wrow] <= cache_wdata;

                bank_rvalid[bank] <= bank_re[bank];
                if (bank_re[bank])
                    rdata_q <= mem[bank_row[bank]];

                if (rst)
                    bank_rvalid[bank] <= 1'b0;
            end
        end
    endgenerate

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= ST_IDLE;
            request_addr <= '0;
            response_addr <= '0;
            previous_word <= '0;
            final_tail <= '0;
            prepare_busy <= 1'b0;
            prepare_done <= 1'b0;
            cache_we <= 1'b0;
            cache_waddr <= '0;
            cache_wdata <= '0;
        end else begin
            prepare_done <= 1'b0;
            cache_we <= 1'b0;

            if (src_re) begin
                response_addr <= request_addr;
                request_addr <= request_addr + 1'b1;
            end

            case (state)
                ST_IDLE: begin
                    prepare_busy <= 1'b0;
                    if (prepare_start) begin
                        state <= ST_PASS0;
                        request_addr <= '0;
                        prepare_busy <= 1'b1;
                    end
                end

                ST_PASS0: begin
                    if (src_rvalid) begin
                        if (response_addr < WORDS-1) begin
                            cache_we <= 1'b1;
                            cache_waddr <= response_addr;
                            cache_wdata <= src_rdata;
                        end else begin
                            final_tail <= src_rdata[4:0];
                            request_addr <= '0;
                            state <= ST_PASS1;
                        end
                    end
                end

                ST_PASS1: begin
                    if (src_rvalid) begin
                        cache_we <= 1'b1;
                        cache_waddr <= 9'd138 + response_addr;
                        if (response_addr == 0)
                            cache_wdata <= {src_rdata[122:0], final_tail};
                        else if (response_addr == WORDS-1)
                            cache_wdata <= {118'b0, src_rdata[4:0],
                                            previous_word[127:123]};
                        else
                            cache_wdata <= {src_rdata[122:0],
                                            previous_word[127:123]};
                        previous_word <= src_rdata;

                        if (response_addr == WORDS-1)
                            state <= ST_SENTINEL;
                    end
                end

                ST_SENTINEL: begin
                    cache_we <= 1'b1;
                    cache_waddr <= 9'd277;
                    cache_wdata <= '0;
                    state <= ST_IDLE;
                    prepare_busy <= 1'b0;
                    prepare_done <= 1'b1;
                end

                default: state <= ST_IDLE;
            endcase
        end
    end

    initial begin
        if (N != 17669 || WORDS != 139 || BANKS != 8)
            $error("hqc_mul_operand_banked8 is specialized for HQC-128");
    end
endmodule
