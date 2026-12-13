// Experimental standalone HQC-1 secret sampler. Not wired into the KEM.
// LIMB_W=0 selects A (official Support2 mapping); 32/64 select B.
(* use_dsp = "no" *)
module hqc51_secret_sampler_ooc #(
    parameter int LIMB_W = 0
) (
    input logic clk, rst_n, start,
    input logic [31:0] rand_word,
    input logic rand_valid,
    output wire rand_ready, busy, done, idx_valid,
    output wire [6:0] idx_addr,
    output wire [14:0] idx_data
);
    localparam int WEIGHT=67;
    wire scan_ready, scan_valid;
    wire [31:0] scan_word;
    hqc_support2_public_scan #(.WEIGHT(WEIGHT),.STREAM_RETIRE(1),.SINGLE_PREFETCH(1),
                              .PREMAPPED(LIMB_W!=0)) u_scan (
        .clk,.rst_n,.start,.rand_word(scan_word),.rand_valid(scan_valid),.rand_ready(scan_ready),
        .busy,.done,.idx_valid,.idx_addr,.idx_data
    );

    if (LIMB_W==0) begin : g_a
        assign rand_ready=scan_ready;
        assign scan_word=rand_word;
        assign scan_valid=rand_valid;
    end else begin : g_b
        typedef enum logic [1:0] {IDLE, LOAD, MAP} state_t;
        state_t state_q;
        logic [255:0] block_q;
        logic [2:0] word_q, limb_q;
        logic [6:0] index_q;
        logic [14:0] carry_q, candidate_q;
        logic candidate_valid_q;
        wire last_limb=limb_q==3'(256/LIMB_W-1);
        wire [14:0] radix=15'd17669-15'(index_q);
        // Shift the low limb out and the reduced limb in. After a full
        // rotation block_q is the new 256-bit remainder in original order.
        wire [LIMB_W+14:0] product=block_q[LIMB_W-1:0]*radix;
        wire [LIMB_W+14:0] step=product+carry_q;
        assign rand_ready=state_q==LOAD;
        assign scan_word={17'd0,candidate_q};
        assign scan_valid=candidate_valid_q;

        always_ff @(posedge clk) begin
            if (!rst_n) begin
                state_q<=IDLE;
                candidate_valid_q<=0;
                word_q<=0;
                limb_q<=0;
                carry_q<=0;
                index_q<=0;
            end else begin
                candidate_valid_q<=0;
                case (state_q)
                    IDLE: if (start && !busy) begin
                        word_q<=0;
                        index_q<=0;
                        state_q<=LOAD;
                    end
                    LOAD: if (rand_valid) begin
                        block_q<={rand_word,block_q[255:32]};
                        word_q<=word_q+1'b1;
                        if (word_q==7) begin
                            limb_q<=0;
                            carry_q<=0;
                            state_q<=MAP;
                        end
                    end
                    MAP: begin
                        block_q<={step[LIMB_W-1:0],block_q[255:LIMB_W]};
                        carry_q<=step[LIMB_W+:15];
                        limb_q<=limb_q+1'b1;
                        if (last_limb) begin
                            candidate_q<=15'(index_q)+step[LIMB_W+:15];
                            candidate_valid_q<=1;
                            index_q<=index_q+1'b1;
                            limb_q<=0;
                            carry_q<=0;
                            if (index_q==7'(WEIGHT-1)) state_q<=IDLE;
                            else if (index_q[2:0]==7) state_q<=LOAD;
                        end
                    end
                    default: state_q<=IDLE;
                endcase
            end
        end
`ifndef SYNTHESIS
        initial assert (LIMB_W==32 || LIMB_W==64) else $fatal(1,"Unsupported limb width");
        always @(posedge clk) if (rst_n && candidate_valid_q)
            assert (scan_ready) else $fatal(1,"Lost a mapped candidate");
`endif
    end
endmodule
