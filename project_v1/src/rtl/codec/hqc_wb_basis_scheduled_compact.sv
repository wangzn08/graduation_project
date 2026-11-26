// Experimental rank-budget WB kernel. Original kernel remains the control.
module hqc_wb_basis_scheduled #(parameter bit EXTERNAL_ARITH=0,
                           parameter bit SYNC_ANCHOR=0) (
    input logic clk,rst_n,init,step_valid,
    output wire step_ready,
    input logic [7:0] symbol_in,anchor_value,inverse_weight,inverse_anchor,point,next_point,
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
        UPDATE,DRAIN,EVAL_READ,EVAL_INIT,EVAL_RUN,PAD} state_t;
    (* fsm_encoding="one_hot" *) state_t state;
    logic initialized,pivot_q,zero_ratio_q,first_q;
    logic [5:0] index_q,age_q;
`ifdef HQC_DECODE_WB_DRAIN_PREFETCH
    localparam logic [5:0] SERVICE_AGE=7;
    wire lead_read=state==DRAIN;
`else
    localparam logic [5:0] SERVICE_AGE=8;
    wire lead_read=state==EVAL_READ;
`endif
    logic [6:0] rank_q[0:1];
    wire [4:0] bound[0:1];
    assign bound[0]=(rank_q[0]-7'd2)>>1;
    assign bound[1]=(rank_q[1]-7'd1)>>1;
    logic [4:0] k_q,remaining_q[0:1];
`ifdef HQC_DECODE_GF_ENABLE
    logic [1:0] eval_product_active;
    always_ff @(posedge clk) begin
        if(!rst_n) eval_product_active<=0;
        else for(int r=0;r<2;r++) begin
            if(state==EVAL_INIT)
                eval_product_active[r]<=(!zero_ratio_q || r!=pivot_q) && (bound[r]!=0 || r==pivot_q);
            else if(state!=EVAL_RUN || remaining_q[r]==1)
                eval_product_active[r]<=0;
        end
    end
`else
    wire [1:0] eval_product_active={remaining_q[1]!=0,remaining_q[0]!=0};
`endif
    logic [7:0] scale_q,h_q,ia_q,a_q,next_a_q,reciprocal_q,ratio_q;
    logic [7:0] delta_q[0:1],high_q[0:3],acc_q[0:3],cache_q[0:3];
    logic [3:0] read_enable,write_enable_q;
    logic [4:0] read_address[0:3],write_address_q;
    logic [7:0] write_data_q[0:3],gf_a[0:3],gf_b[0:3];
    wire [7:0] read_data[0:3],product[0:3],inverse_delta;
    wire choose_pivot=delta_q[0]!=0 && (delta_q[1]==0 || rank_q[0]<rank_q[1]) ? 1'b0 : 1'b1;
    wire accept=step_valid && step_ready;
    assign step_ready=initialized && index_q<30 && state==IDLE && !init && !peek_valid;
    assign busy=state!=IDLE;
    assign step_index=index_q;
    assign winner_row=rank_q[0]>rank_q[1];
    assign shared_inverse_a=delta_q[choose_pivot];
    if(EXTERNAL_ARITH) begin : g_external_inv
        assign inverse_delta=shared_inverse_value;
    end else begin : g_local_inv
        gf256_inv u_inverse(.a(shared_inverse_a),.inv(inverse_delta));
    end
    wire initialize=init && state==IDLE;
    for(genvar row_id=0;row_id<2;row_id++) begin : g_coefficients
        (* ram_style="distributed" *) logic [15:0] memory[0:31];
        logic [15:0] read_q;
        logic read_zero_q;
        wire evaluating=lead_read || state==EVAL_INIT || state==EVAL_RUN;
        wire [5:0] live_bound={1'b0,bound[row_id]}+(evaluating && pivot_q==row_id ? 6'd1:6'd0);
        wire we=initialize || write_enable_q[2*row_id];
        wire [4:0] wa=initialize ? 5'd0:write_address_q;
        wire [15:0] wd=initialize ? (row_id==0 ? 16'h0001:16'h0100):
            {write_data_q[2*row_id+1],write_data_q[2*row_id]};
`ifdef HQC_DECODE_WB_DRAIN_PREFETCH
        // The only same-address access is the nonpivot constant at step zero.
        wire lead_forward=lead_read && index_q==0 && !zero_ratio_q && row_id!=pivot_q;
`else
        wire lead_forward=1'b0;
`endif
        always_ff @(posedge clk) begin
            if(read_enable[2*row_id]) begin
                read_q<=lead_forward ? wd : memory[read_address[2*row_id]];
                read_zero_q<=read_address[2*row_id]>live_bound;
            end
            if(we) memory[wa]<=wd;
        end
        assign read_data[2*row_id]=read_zero_q ? 8'd0:read_q[7:0];
        assign read_data[2*row_id+1]=read_zero_q ? 8'd0:read_q[15:8];
`ifndef SYNTHESIS
        always @(posedge clk) if(rst_n) begin
            assert(read_enable[2*row_id]==read_enable[2*row_id+1]) else $fatal(1,"Q/E read enables differ");
            if(read_enable[2*row_id]) assert(read_address[2*row_id]==read_address[2*row_id+1]) else $fatal(1,"Q/E read addresses differ");
            assert(write_enable_q[2*row_id]==write_enable_q[2*row_id+1]) else $fatal(1,"Q/E write enables differ");
`ifdef HQC_DECODE_WB_DRAIN_PREFETCH
            if(lead_read && read_enable[2*row_id])
                assert(lead_forward==(we && wa==read_address[2*row_id]))
                    else $fatal(1,"WB drain prefetch forwarding mismatch");
`endif
        end
`endif
    end
`ifdef HQC_RS_BASIS_FLAT_OPERANDS
    wire high_update = state==UPDATE && !zero_ratio_q;
    wire high_acc = (state==UPDATE || state==DRAIN) && zero_ratio_q;
    wire high_eval = state==EVAL_RUN && eval_product_active[1];
    wire [1:0] high_row = {pivot_q, !pivot_q};
`endif
    for(genvar b=0;b<4;b++) begin : g_product
        assign peek_data[8*b +:8]=read_data[b];
`ifdef HQC_RS_BASIS_FLAT_OPERANDS
        if (b>=2 && EXTERNAL_ARITH) begin : g_flat
            localparam int COL=b-2;
            wire [7:0] a_flat, b_flat;
            assign a_flat =
                (high_q[COL] & {8{high_update && high_row[0]}}) |
                (high_q[COL+2] & {8{high_update && high_row[1]}}) |
                (acc_q[COL] & {8{high_acc && high_row[0]}}) |
                (acc_q[COL+2] & {8{(high_acc && high_row[1]) || high_eval}});
            assign b_flat = (ratio_q & {8{high_update}}) |
                            (next_a_q & {8{high_acc || high_eval}});
            assign shared_mul_a[8*b +:8]=a_flat;
            assign shared_mul_b[8*b +:8]=b_flat;
`ifndef SYNTHESIS
            always @(negedge clk) if(rst_n)
                assert({a_flat,b_flat} === {gf_a[b],gf_b[b]})
                    else $fatal(1,"RS basis operand mismatch lane=%0d",b);
`endif
        end else begin : g_original
`endif
        assign shared_mul_a[8*b +:8]=gf_a[b];
        assign shared_mul_b[8*b +:8]=gf_b[b];
`ifdef HQC_RS_BASIS_FLAT_OPERANDS
        end
`endif
        if(EXTERNAL_ARITH) assign product[b]=shared_mul_product[8*b +:8];
        else gf256_mul u_mul(.a(gf_a[b]),.b(gf_b[b]),.p(product[b]));
    end
    always_comb begin
        read_enable=0;
        for(int b=0;b<4;b++) begin
            read_address[b]=0; gf_a[b]=0; gf_b[b]=0;
            if(state==IDLE && peek_valid) begin read_enable[b]=1; read_address[b]=peek_addr; end
            if(state==RECIPROCAL) begin read_enable[b]=1; read_address[b]=bound[choose_pivot]; end
            if(state==RATIO && bound[pivot_q]!=0) begin read_enable[b]=1; read_address[b]=bound[pivot_q]-1'b1; end
            if(state==UPDATE && k_q>=2) begin read_enable[b]=1; read_address[b]=k_q-2; end
            if(lead_read && (!zero_ratio_q || b/2!=pivot_q)) begin
                read_enable[b]=1; read_address[b]=bound[b/2]+(b/2==pivot_q ? 5'd1 : 5'd0);
            end
            if(state==EVAL_INIT && (!zero_ratio_q || b/2!=pivot_q) &&
               ({1'b0,bound[b/2]}+(b/2==pivot_q ? 6'd1 : 6'd0))!=0) begin
                read_enable[b]=1; read_address[b]=bound[b/2]+(b/2==pivot_q ? 5'd1 : 5'd0)-1'b1;
            end
            if(state==EVAL_RUN && remaining_q[b/2]>1) begin
                read_enable[b]=1; read_address[b]=remaining_q[b/2]-2;
            end
        end
        if(state==IDLE) begin gf_a[0]=symbol_in; gf_b[0]=inverse_weight; end
        else case(state)
            NORMALIZE: begin gf_a[0]=scale_q^(SYNC_ANCHOR ? anchor_value : h_q); gf_b[0]=ia_q; end
            DISCREPANCY: for(int r=0;r<2;r++) begin gf_a[r]=scale_q; gf_b[r]=cache_q[2*r+1]; end
            RATIO: begin gf_a[0]=delta_q[!pivot_q]; gf_b[0]=reciprocal_q; end
            UPDATE: for(int c=0;c<2;c++) begin
                gf_a[c]=high_q[2*pivot_q+c]; gf_b[c]=a_q;
                if(zero_ratio_q) begin gf_a[2+c]=acc_q[2*pivot_q+c]; gf_b[2+c]=next_a_q; end
                else begin gf_a[2+c]=high_q[2*pivot_q+c]; gf_b[2+c]=ratio_q; end
            end
            DRAIN: if(zero_ratio_q) for(int c=0;c<2;c++) begin
                gf_a[2+c]=acc_q[2*pivot_q+c]; gf_b[2+c]=next_a_q;
            end
            EVAL_RUN: for(int b=0;b<4;b++) if(eval_product_active[b/2]) begin gf_a[b]=acc_q[b]; gf_b[b]=next_a_q; end
            default: ;
        endcase
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin state<=IDLE; initialized<=0; index_q<=0; write_enable_q<=0; step_done<=0; peek_done<=0; end
        else begin
            step_done<=0; peek_done<=state==IDLE && peek_valid; write_enable_q<=0;
            if(state!=IDLE) age_q<=age_q+1'b1;
            if(init && state==IDLE) begin
                initialized<=1; index_q<=0; rank_q[0]<=2; rank_q[1]<=1;
                cache_q[0]<=1; cache_q[1]<=0; cache_q[2]<=0; cache_q[3]<=1;
            end else case(state)
                IDLE: if(accept) begin
                    scale_q<=product[0]; h_q<=anchor_value; ia_q<=inverse_anchor;
                    a_q<=point; next_a_q<=next_point; age_q<=0; state<=NORMALIZE;
                end
                NORMALIZE: begin scale_q<=product[0]; state<=DISCREPANCY; end
                DISCREPANCY: begin
                    for(int r=0;r<2;r++) delta_q[r]<=cache_q[2*r]^product[r];
                    state<=RECIPROCAL;
                end
                RECIPROCAL: begin
                    pivot_q<=choose_pivot; reciprocal_q<=inverse_delta;
                    zero_ratio_q<=delta_q[!choose_pivot]==0; state<=RATIO;
                end
                RATIO: begin
                    ratio_q<=product[0]; k_q<=bound[pivot_q]; first_q<=1;
                    write_address_q<=bound[pivot_q]+1'b1;
                    for(int b=0;b<4;b++) begin
                        high_q[b]<=read_data[b];
                        if(b/2==pivot_q) begin
                            write_enable_q[b]<=1; write_data_q[b]<=read_data[b]; acc_q[b]<=read_data[b];
                        end
                    end
                    state<=UPDATE;
                end
                UPDATE: begin
                    write_address_q<=k_q;
                    for(int c=0;c<2;c++) begin
                        write_enable_q[2*pivot_q+c]<=1;
                        write_data_q[2*pivot_q+c]<=product[c]^(k_q!=0 ? read_data[2*pivot_q+c] : 8'd0);
                        if(!zero_ratio_q) begin
                            write_enable_q[2*(!pivot_q)+c]<=1;
                            write_data_q[2*(!pivot_q)+c]<=high_q[2*(!pivot_q)+c]^product[2+c];
                        end else if(!first_q) acc_q[2*pivot_q+c]<=product[2+c]^write_data_q[2*pivot_q+c];
                    end
                    for(int b=0;b<4;b++) high_q[b]<=k_q!=0 ? read_data[b] : 8'd0;
                    first_q<=0;
                    if(k_q==0) state<=DRAIN; else k_q<=k_q-1'b1;
                end
                DRAIN: begin
                    if(zero_ratio_q) for(int c=0;c<2;c++) cache_q[2*pivot_q+c]<=product[2+c]^write_data_q[2*pivot_q+c];
`ifdef HQC_DECODE_WB_DRAIN_PREFETCH
                    state<=EVAL_INIT;
`else
                    state<=EVAL_READ;
`endif
                end
                EVAL_READ: state<=EVAL_INIT;
                EVAL_INIT: begin
                    for(int r=0;r<2;r++) begin
                        remaining_q[r]<=zero_ratio_q && r==pivot_q ? 5'd0 : bound[r]+(r==pivot_q ? 5'd1 : 5'd0);
                        if(!zero_ratio_q || r!=pivot_q) for(int c=0;c<2;c++) begin
                            acc_q[2*r+c]<=read_data[2*r+c]; cache_q[2*r+c]<=read_data[2*r+c];
                        end
                    end
                    state<=zero_ratio_q && bound[!pivot_q]==0 ? PAD : EVAL_RUN;
                end
                EVAL_RUN: begin
                    for(int r=0;r<2;r++) if(remaining_q[r]!=0) begin
                        remaining_q[r]<=remaining_q[r]-1'b1;
                        for(int c=0;c<2;c++) begin
                            acc_q[2*r+c]<=product[2*r+c]^read_data[2*r+c];
                            if(remaining_q[r]==1) cache_q[2*r+c]<=product[2*r+c]^read_data[2*r+c];
                        end
                    end
                    if(remaining_q[0]<=1 && remaining_q[1]<=1) state<=PAD;
                end
                PAD: ;
                default: state<=IDLE;
            endcase
            if((state==PAD || (state==EVAL_RUN && remaining_q[0]<=1 && remaining_q[1]<=1)) &&
                age_q>=index_q+SERVICE_AGE) begin
                rank_q[pivot_q]<=rank_q[pivot_q]+2;
                index_q<=index_q+1'b1; step_done<=1; state<=IDLE;
            end
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n) begin
`ifdef HQC_DECODE_GF_ENABLE
        if(state==EVAL_RUN)
            assert(eval_product_active=={remaining_q[1]!=0,remaining_q[0]!=0})
                else $fatal(1,"Horner arithmetic enable changed");
`endif
        if(state==RECIPROCAL) begin
            assert(delta_q[0]!=0 || delta_q[1]!=0) else $fatal(1,"ranked zero discrepancy pair");
            assert(int'(bound[0])+int'(bound[1])==int'(index_q)) else $fatal(1,"ranked sum invariant");
            if(delta_q[!choose_pivot]!=0)
                assert(bound[choose_pivot]<=bound[!choose_pivot]) else $fatal(1,"ranked pivot bound");
        end
        if(state!=IDLE) assert(age_q<=index_q+10) else $fatal(1,"ranked deadline overrun");
`ifdef HQC_DECODE_WB_DRAIN_PREFETCH
        if(state!=IDLE) assert(age_q<=index_q+SERVICE_AGE)
            else $fatal(1,"WB drain-prefetch calendar missed");
`endif
        if(init) assert(state==IDLE) else $fatal(1,"ranked init while busy");
    end
`endif
endmodule
