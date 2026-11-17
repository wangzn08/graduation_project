// Experimental reduced-WB basis kernel only, not a complete RS decoder.
// Four private 32x8 SDP coefficient banks; four shared GF products per cycle.
module hqc_wb_basis_retire #(parameter bit EXTERNAL_ARITH=0,
                           parameter bit SYNC_ANCHOR=0) (
    input logic clk, rst_n,
    input logic init,
    input logic step_valid,
    output wire step_ready,
    input logic [7:0] symbol_in, anchor_value, inverse_weight, inverse_anchor,
    input logic [7:0] point, next_point,
    output wire busy,
    output logic step_done,
    output wire [5:0] step_index,
    output wire winner_row,
    input logic peek_valid,
    input logic [4:0] peek_addr,
    output logic peek_done,
    output wire [31:0] peek_data,
    output wire [31:0] shared_mul_a,shared_mul_b,
    input wire [31:0] shared_mul_product,
    output wire [7:0] shared_inverse_a,
    input wire [7:0] shared_inverse_value
);
    typedef enum logic [3:0] {IDLE,NORMALIZE,DISCREPANCY,RECIPROCAL,RATIO,
                              UPDATE,EVALUATE,DRAIN} state_t;
    state_t state;
    logic initialized;
    logic [5:0] index_q;
    logic [4:0] k_q;
    logic [6:0] rank_q [0:1];
    logic pivot_q,first_q;
    logic [7:0] scale_q,h_q,ia_q,a_q,next_a_q,reciprocal_q,ratio_q;
    logic [7:0] delta_q [0:1];
    logic [7:0] high_q [0:3],low_q [0:3],next_high_q [0:3];
    logic [7:0] cache_q [0:3],acc_q [0:3];
    wire [7:0] read_data [0:3];
    logic read_enable;
    logic [4:0] read_addr;
    logic write_valid_q;
    logic [4:0] write_addr_q;
    logic [7:0] write_data_q [0:3];
    logic [7:0] gf_a [0:3],gf_b [0:3];
    wire [7:0] gf_product [0:3];
    logic [7:0] coefficient [0:3],selected_low [0:3];
    wire choose_pivot = delta_q[0]!=0 && (delta_q[1]==0 || rank_q[0]<rank_q[1]) ? 1'b0 : 1'b1;
    wire [7:0] inverse_delta;
    wire accept = step_valid && step_ready;
    assign busy = state!=IDLE;
    assign step_ready = initialized && index_q<30 && state==IDLE && !init && !peek_valid;
    assign step_index = index_q;
    assign winner_row=rank_q[0]>rank_q[1];
    assign shared_inverse_a=delta_q[choose_pivot];
    if(EXTERNAL_ARITH) begin : g_external_inverse
        assign inverse_delta=shared_inverse_value;
    end else begin : g_local_inverse
        gf256_inv u_inverse (.a(shared_inverse_a),.inv(inverse_delta));
    end
    for(genvar b=0;b<4;b++) begin : g_bank
        (* ram_style="distributed" *) logic [7:0] coefficients [0:31];
        logic [7:0] read_q;
        wire initialize_bank=init && state==IDLE;
        wire coefficient_we=initialize_bank || write_valid_q;
        wire [4:0] coefficient_waddr=initialize_bank ? 5'd0 : write_addr_q;
        wire [7:0] coefficient_wdata=initialize_bank ? (b==0 || b==3 ? 8'd1 : 8'd0) : write_data_q[b];
        assign read_data[b]=read_q;
        assign peek_data[8*b +:8]=read_q;
        assign shared_mul_a[8*b +:8]=gf_a[b];
        assign shared_mul_b[8*b +:8]=gf_b[b];
        if(EXTERNAL_ARITH) begin : g_external_product
            assign gf_product[b]=shared_mul_product[8*b +:8];
        end else begin : g_local_product
            gf256_mul u_product (.a(gf_a[b]),.b(gf_b[b]),.p(gf_product[b]));
        end
        always_ff @(posedge clk) begin
            if(read_enable) read_q<=coefficients[read_addr];
            if(coefficient_we) coefficients[coefficient_waddr]<=coefficient_wdata;
        end
    end
    always_comb begin
        read_enable=1'b0; read_addr=0;
        if(state==IDLE && peek_valid) begin read_enable=1'b1; read_addr=peek_addr; end
        else if(accept) begin read_enable=1'b1; read_addr=index_q[4:0]; end
        else if(state==NORMALIZE && index_q!=0) begin
            read_enable=1'b1; read_addr=index_q[4:0]-1'b1;
        end else if(state==UPDATE && k_q>=2) begin
            read_enable=1'b1; read_addr=k_q-2;
        end
        for(int b=0;b<4;b++) begin
            gf_a[b]=0; gf_b[b]=0;
            selected_low[b]=(index_q==29 && !first_q) ? read_data[b] : low_q[b];
            if(k_q==0) selected_low[b]=0;
            coefficient[b]=0;
        end
        if(accept) begin gf_a[0]=symbol_in; gf_b[0]=inverse_weight; end
        else case(state)
            NORMALIZE: begin gf_a[0]=scale_q^(SYNC_ANCHOR ? anchor_value : h_q); gf_b[0]=ia_q; end
            DISCREPANCY: for(int r=0;r<2;r++) begin
                gf_a[r]=scale_q; gf_b[r]=cache_q[2*r+1];
            end
            RATIO: begin gf_a[0]=delta_q[!pivot_q]; gf_b[0]=reciprocal_q; end
            UPDATE: for(int component=0;component<2;component++) begin
                gf_a[component]=high_q[2*pivot_q+component];
                gf_b[component]=a_q;
                gf_a[2+component]=high_q[2*pivot_q+component];
                gf_b[2+component]=ratio_q;
            end
            EVALUATE: for(int b=0;b<4;b++) begin gf_a[b]=acc_q[b]; gf_b[b]=next_a_q; end
            default: ;
        endcase
        for(int component=0;component<2;component++) begin
            coefficient[2*pivot_q+component]=gf_product[component]^selected_low[2*pivot_q+component];
            coefficient[2*(!pivot_q)+component]=high_q[2*(!pivot_q)+component]^gf_product[2+component];
        end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state<=IDLE; initialized<=0; index_q<=0; write_valid_q<=0;
            step_done<=0; peek_done<=0;
        end else begin
            step_done<=0;
            peek_done<=peek_valid && state==IDLE;
            write_valid_q<=0;
            if(init && state==IDLE) begin
                initialized<=1; index_q<=0;
                // Offset signed ranks by two, preserving their order.
                rank_q[0]<=2; rank_q[1]<=1;
                cache_q[0]<=1; cache_q[1]<=0; cache_q[2]<=0; cache_q[3]<=1;
            end else case(state)
                IDLE: if(accept) begin
                    scale_q<=gf_product[0]; h_q<=anchor_value; ia_q<=inverse_anchor;
                    a_q<=point; next_a_q<=next_point;
                    k_q<=index_q[4:0]; first_q<=1;
                    state<=NORMALIZE;
                end
                NORMALIZE: begin
                    scale_q<=gf_product[0];
                    for(int b=0;b<4;b++) high_q[b]<=read_data[b];
                    state<=DISCREPANCY;
                end
                DISCREPANCY: begin
                    for(int r=0;r<2;r++) delta_q[r]<=cache_q[2*r]^gf_product[r];
                    for(int b=0;b<4;b++) low_q[b]<=index_q!=0 ? read_data[b] : 0;
                    state<=RECIPROCAL;
                end
                RECIPROCAL: begin pivot_q<=choose_pivot; reciprocal_q<=inverse_delta; state<=RATIO; end
                RATIO: begin
                    ratio_q<=gf_product[0]; write_valid_q<=1; write_addr_q<=index_q[4:0]+1'b1;
                    for(int b=0;b<4;b++) begin
                        write_data_q[b]<=b/2==pivot_q ? high_q[b] : 0;
                        acc_q[b]<=b/2==pivot_q ? high_q[b] : 0;
                    end
                    state<=UPDATE;
                end
                UPDATE: begin
                    write_valid_q<=1; write_addr_q<=k_q;
                    for(int b=0;b<4;b++) begin
                        write_data_q[b]<=coefficient[b]; next_high_q[b]<=selected_low[b];
                    end
                    first_q<=0;
                    if(index_q==29) begin
                        for(int b=0;b<4;b++) high_q[b]<=selected_low[b];
                        if(k_q==0) state<=DRAIN; else k_q<=k_q-1'b1;
                    end else state<=EVALUATE;
                end
                EVALUATE: begin
                    for(int b=0;b<4;b++) begin
                        acc_q[b]<=gf_product[b]^write_data_q[b];
                        high_q[b]<=next_high_q[b];
                        low_q[b]<=read_data[b];
                    end
                    if(k_q==0) begin
                        for(int b=0;b<4;b++) cache_q[b]<=gf_product[b]^write_data_q[b];
                        rank_q[pivot_q]<=rank_q[pivot_q]+2;
                        index_q<=index_q+1'b1; step_done<=1; state<=IDLE;
                    end else begin k_q<=k_q-1'b1; state<=UPDATE; end
                end
                DRAIN: begin
                    rank_q[pivot_q]<=rank_q[pivot_q]+2;
                    index_q<=index_q+1'b1; step_done<=1; state<=IDLE;
                end
                default: state<=IDLE;
            endcase
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n) begin
        if(state==RECIPROCAL) assert(delta_q[0]!=0 || delta_q[1]!=0)
            else $fatal(1,"WB zero discrepancy pair");
        if(init) assert(state==IDLE) else $fatal(1,"WB init while busy");
    end
`endif
endmodule
