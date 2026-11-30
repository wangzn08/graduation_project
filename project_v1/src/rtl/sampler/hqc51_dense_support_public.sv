// Fixed scan of all output words: no secret-selected storage read or write.
module hqc51_dense_support_public #(parameter bit RETAINED=0) (
    input logic clk,rst_n,start,
    input logic index_valid,
    input logic [14:0] index_data,
    input logic [76*15-1:0] retained_slots,
    input logic [75:0] retained_repairs,
    output wire index_ready,busy,
    output logic word_valid,done,
    output logic [9:0] word_addr,
    output logic [31:0] word_data
);
    localparam int WEIGHT=76, WORDS=553;
    typedef enum logic [1:0] {IDLE, LOAD, SCAN, FLUSH} state_t;
    state_t state_q;
    logic [6:0] load_q;
    logic [9:0] row_q, match_row_q;
    logic match_valid_q;
    logic [9:0] slot_row[0:WEIGHT-1];
    logic [3:0] slot_group[0:WEIGHT-1];
    logic [7:0] slot_bit[0:WEIGHT-1];
    logic [3:0] matched_group_q[0:WEIGHT-1];
    wire [31:0] combined;
    assign index_ready=state_q==LOAD;
    assign busy=state_q!=IDLE;
    for (genvar i=0;i<WEIGHT;i++) begin : g_slot
        if (RETAINED) begin : g_external
            wire [14:0] position=retained_slots[15*i+:15];
            assign slot_row[i]=position[14:5];
            assign slot_group[i]=4'b1<<position[4:3];
            assign slot_bit[i]=8'b1<<position[2:0];
        end else begin : g_internal
            always_ff @(posedge clk) if (state_q==LOAD && index_valid && load_q==7'(i)) begin
                slot_row[i]<=index_data[14:5];
                slot_group[i]<=4'b1<<index_data[4:3];
                slot_bit[i]<=8'b1<<index_data[2:0];
            end
        end
        // Hoist upper address match out of each bit's OR reduction.
        always_ff @(posedge clk) if (state_q==SCAN)
            matched_group_q[i]<=slot_group[i] & {4{slot_row[i]==row_q &&
                (!RETAINED || !retained_repairs[i])}};
    end
    for (genvar j=0;j<32;j++) begin : g_bit
`ifdef HQC_DENSE_LUT6_REDUCE
        localparam int GROUPS=(WEIGHT+2)/3;
        wire [GROUPS-1:0] contributions;
        for (genvar g=0;g<GROUPS;g++) begin : g_reduce
            wire [5:0] inputs;
            for (genvar t=0;t<3;t++) begin : g_slot_input
                if (3*g+t<WEIGHT) begin : g_present
                    assign inputs[2*t]=matched_group_q[3*g+t][j/8];
                    assign inputs[2*t+1]=slot_bit[3*g+t][j%8];
                end else assign inputs[2*t+:2]=0;
            end
            // One LUT implements (I0&I1) | (I2&I3) | (I4&I5).
            LUT6 #(.INIT(64'hfffff888f888f888)) u_term(
                .I0(inputs[0]),.I1(inputs[1]),.I2(inputs[2]),.I3(inputs[3]),
                .I4(inputs[4]),.I5(inputs[5]),.O(contributions[g]));
        end
`else
        wire [WEIGHT-1:0] contributions;
        for (genvar i=0;i<WEIGHT;i++) begin : g_contrib
            assign contributions[i]=matched_group_q[i][j/8] && slot_bit[i][j%8];
        end
`endif
        wire repaired;
        if (RETAINED) begin : g_repair
            wire [2:0] from_row;
            for (genvar r=0;r<3;r++) begin : g_row
                if (32*r+j<WEIGHT)
                    assign from_row[r]=match_row_q==10'(r) && retained_repairs[32*r+j];
                else assign from_row[r]=0;
            end
            assign repaired=|from_row;
        end else assign repaired=0;
        assign combined[j]=(|contributions) || repaired;
    end
    always_ff @(posedge clk) begin
        if (state_q==SCAN) match_row_q<=row_q;
        if (match_valid_q) begin
            word_addr<=match_row_q;
            word_data<=combined;
        end
        if (!rst_n) begin
            state_q<=IDLE; load_q<=0; row_q<=0;
            match_valid_q<=0; word_valid<=0; done<=0;
        end else begin
            match_valid_q<=state_q==SCAN;
            word_valid<=match_valid_q;
            done<=match_valid_q && match_row_q==10'(WORDS-1);
            case (state_q)
                IDLE: if (start) begin load_q<=0; row_q<=0; state_q<=RETAINED ? SCAN : LOAD; end
                LOAD: if (index_valid) begin
                    load_q<=load_q+1'b1;
                    if (load_q==7'(WEIGHT-1)) state_q<=SCAN;
                end
                SCAN: if (row_q==10'(WORDS-1)) state_q<=FLUSH;
                      else row_q<=row_q+1'b1;
                FLUSH: state_q<=IDLE;
                default: state_q<=IDLE;
            endcase
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if (rst_n && index_ready && index_valid)
        assert(index_data<15'd17669) else $fatal(1,"Dense support input is outside the ring");
`endif
endmodule

module hqc51_dense_support_pack128 (
    input logic clk,rst_n,word_valid,
    input logic [9:0] word_addr,
    input logic [31:0] word_data,
    output logic packed_valid,
    output logic [7:0] packed_addr,
    output logic [127:0] packed_data
);
    logic [31:0] held_q[0:2];
    always_ff @(posedge clk) begin
        packed_valid<=0;
        if (rst_n && word_valid) begin
            if (word_addr==10'd552 || word_addr[1:0]==2'd3) begin
                packed_valid<=1;
                packed_addr<=word_addr[9:2];
                packed_data<=word_addr==10'd552 ? {96'd0,word_data} :
                    {word_data,held_q[2],held_q[1],held_q[0]};
            end else held_q[word_addr[1:0]]<=word_data;
        end
    end
endmodule
