// Isolated two-seed engine. H sink always accepts; secret sink may stall.
module hqc51_join_core(input logic clk,rst_n,start,
`ifdef HQC51_JOIN_INTEGRATED
    input wire [1599:0] active_state,round_result,
    output wire [4:0] join_round,output wire join_step,join_restore,join_load,join_clear,
    output wire [1:0] join_lane, output wire [63:0] join_seed,
    output logic [1599:0] parked,
`endif
    input logic [255:0] secret_seed,public_seed,
    input logic take, output logic valid, output logic [63:0] secret_word,
    output logic h_we,h_done, output logic [7:0] h_addr,
    output logic [127:0] h_data);
    typedef enum logic [3:0] {IDLE,SL,SP,SAVE,HL,HP,REST,WAIT_SLOT,CONT} phase_t;
    phase_t phase;
    logic [1:0] lane;
    logic [4:0] round_q,block_q,dblock,rd_lane;
    logic [3:0] beat_q;
    logic writing,pub,wr_slot,rd_slot;
    logic [1:0] full;
    logic [63:0] lo[0:31],hi[0:31],carry;
    wire [127:0] beat;
    wire step=phase==SP || phase==HP || phase==CONT;
    wire cap=step && round_q==23;
    wire [4:0] wa={wr_slot,beat_q},ra={rd_slot,rd_lane[4:1]};
    assign valid=full[rd_slot];
    assign secret_word=rd_lane[0]?hi[ra]:lo[ra];
`ifdef HQC51_JOIN_INTEGRATED
    assign join_step=step; assign join_round=round_q; assign join_restore=phase==REST;
    assign join_load=phase==SL || phase==HL; assign join_clear=join_load && lane==0;
    assign join_lane=lane;
    assign join_seed=phase==SL?secret_seed[lane*64+:64]:public_seed[lane*64+:64];
    logic [1087:0] rate_q;
    always_ff @(posedge clk) begin
        if(phase==SAVE) parked<=active_state;
        if(cap) rate_q<=round_result[1087:0];
        else if(writing) rate_q<=rate_q>>128;
    end
    assign beat=rate_q[127:0];
`else
    hqc51_join_probe dp(.clk,.seed_load(phase==SL || phase==HL),
        .clear_seed((phase==SL || phase==HL)&&lane==0),.restore(phase==REST),
        .park(phase==SAVE),.seed_lane(lane),
        .seed_data(phase==SL?secret_seed[lane*64+:64]:public_seed[lane*64+:64]),
        .round_index(round_q),.step,.capture(cap),.drain(writing),.beat);
`endif
    always_ff @(posedge clk) if(writing && !pub) begin
        lo[wa]<=beat[63:0]; hi[wa]<=beat[127:64];
    end
    always_ff @(posedge clk) begin
        if(!rst_n || start) begin
            phase<=start && rst_n ? SL : IDLE;
            lane<=0; round_q<=0; block_q<=0; writing<=0; pub<=0;
            wr_slot<=0; rd_slot<=0; rd_lane<=0; full<=0; h_we<=0;
            h_done<=0; h_addr<='1; beat_q<=0; dblock<=0; carry<=0;
        end else begin
            h_we<=0;
            if(valid && take) begin
                if(rd_lane==16) begin full[rd_slot]<=0; rd_slot<=!rd_slot;rd_lane<=0;end
                else rd_lane<=rd_lane+1'b1;
            end
            if(writing) begin
                beat_q<=beat_q+1'b1;
                if(pub) begin
                    if(dblock==16 || beat_q!=8 || dblock[0]) begin
                        h_we<=1; h_addr<=h_addr+1'b1;
                        h_data<=dblock==16 && beat_q==2 ? {123'b0,beat[4:0]} :
                                dblock[0]?{beat[63:0],carry}:beat;
                    end
                    carry<=beat_q==8?beat[63:0]:beat[127:64];
                end
                if(beat_q==8 || (pub && dblock==16 && beat_q==2)) begin
                    writing<=0;
                    if(!pub) begin full[wr_slot]<=1;wr_slot<=!wr_slot;end
                    else if(dblock==16) h_done<=1;
                end
            end
            if(phase==SL || phase==HL) begin
                lane<=lane+1'b1;
                if(lane==3) phase<=phase==SL?SP:HP;
            end
            if(step) round_q<=cap?0:round_q+1'b1;
            if(cap) begin
                writing<=1;pub<=phase==HP;beat_q<=0;dblock<=block_q;
                block_q<=block_q+1'b1;
                if(phase==SP && block_q==1) begin phase<=SAVE;block_q<=0;end
                if(phase==HP && block_q==16) phase<=REST;
                if(phase==CONT) phase<=WAIT_SLOT;
            end
            if(phase==SAVE) phase<=HL;
            if(phase==REST) phase<=WAIT_SLOT;
            if(phase==WAIT_SLOT && !writing && !full[wr_slot]) phase<=CONT;
        end
    end
endmodule
