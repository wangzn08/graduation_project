// Functional recovery baseline. Conservative division calendar; shared arithmetic.
// Independent bounded-decoder contract, not C invalid-payload compatibility.
module hqc_wb_recover #(
    parameter POLYNOMIAL_FILE="",parameter OUTPUT_METADATA_FILE="",
    parameter bit PIPELINED_DIVISION=1
) (
    input logic clk,rst_n,init,start,
    input logic winner_row,
    output wire coefficient_read,
    output wire [4:0] coefficient_address,
    input logic coefficient_ready,coefficient_valid,
    input logic [31:0] coefficient_data,
    output wire anchor_read,
    output wire [4:0] anchor_base,
    input logic anchor_ready,anchor_valid,
    input logic [31:0] anchor_data,
    output logic [31:0] mul_a,mul_b,
    input logic [31:0] mul_product,
    output wire [7:0] inverse_a,
    input logic [7:0] inverse_value,
    output wire [127:0] message,
    output wire out_valid,
    input logic out_ready,
    output wire uncorrectable,
    output logic done,
    output wire ready
);
    typedef enum logic [4:0] {IDLE,CLEAR,WAIT_START,LOAD,LOAD_DRAIN,LOAD_GUARD,
        NUM_ISSUE,NUM_DRAIN,DIV_INV,DIV_HEAD,DIV_RATIO,DIV_CLEAR,DIV_READ,
        DIV_APPLY,DIV_WAIT,DIV_NEXT,REM_READ,REM_CHECK,OUT_READ,OUT_HORNER,
        OUT_SCALE,OUTPUT_WORD,PIPE_RUN,PIPE_DRAIN} state_t;
    state_t state;
    logic [7:0] polynomial[0:16];
    logic [15:0] output_metadata[0:15];
    initial begin
        $readmemh(POLYNOMIAL_FILE,polynomial);
        $readmemh(OUTPUT_METADATA_FILE,output_metadata);
    end
    logic [7:0] q_cache[0:15],e_cache[0:15],f_cache[0:15];
    logic [7:0] accumulator_q[0:3];
    logic [127:0] message_q;
    logic winner_q,bad_q,e_nonzero_q;
    logic [3:0] degree_q,power_q,load_issue_q,load_tag_q;
    logic load_pending_q;
    logic [2:0] clear_row_q,num_group_q,num_tag_group_q;
    logic [3:0] num_j_q,num_tag_j_q;
    logic num_pending_q,num_last_q;
    logic [1:0] group_q,out_group_q;
    logic [3:0] horner_k_q;
    logic [7:0] reciprocal_q,factor_q;
    logic [7:0] next_lead_q;
    logic [3:0] ram_re,wb_we_q;
    logic [2:0] ram_address[0:3],wb_address_q[0:3];
    logic [7:0] wb_data_q[0:3];
    wire [7:0] ram_data[0:3];
    wire [4:0] head_index={1'b0,power_q}+{1'b0,degree_q};
    wire [7:0] loaded_q=winner_q ? coefficient_data[23:16] : coefficient_data[7:0];
    wire [7:0] loaded_e=winner_q ? coefficient_data[31:24] : coefficient_data[15:8];
    assign ready=state==WAIT_START;
    assign coefficient_read=state==LOAD && coefficient_ready;
    assign coefficient_address={1'b0,load_issue_q};
    assign anchor_read=state==OUT_READ && anchor_ready;
    assign anchor_base=5'd14+{1'b0,out_group_q,2'b0};
    assign inverse_a=e_nonzero_q ? e_cache[degree_q] : 8'd1;
    assign out_valid=state==OUTPUT_WORD;
    assign message=message_q;
    assign uncorrectable=out_valid && bad_q;
    for(genvar bank=0;bank<4;bank++) begin : g_r
        (* ram_style="distributed" *) logic [7:0] memory[0:7];
        logic [7:0] read_q;
        logic forward_q;
        logic [7:0] forward_data_q;
        wire clear_head=state==DIV_CLEAR && head_index[1:0]==2'(bank);
        wire we=state==CLEAR || clear_head || wb_we_q[bank];
        wire [2:0] waddr=state==CLEAR ? clear_row_q : (clear_head ? head_index[4:2] : wb_address_q[bank]);
        wire [7:0] wdata=state==CLEAR || clear_head ? 8'd0 : wb_data_q[bank];
        assign ram_data[bank]=forward_q ? forward_data_q : read_q;
        always_ff @(posedge clk) begin
            if(ram_re[bank]) read_q<=memory[ram_address[bank]];
            forward_q<=ram_re[bank] && we && ram_address[bank]==waddr;
            if(ram_re[bank] && we && ram_address[bank]==waddr) forward_data_q<=wdata;
            if(we) memory[waddr]<=wdata;
        end
    end
    always_comb begin
        ram_re=0; mul_a=0; mul_b=0;
        for(int b=0;b<4;b++) ram_address[b]=0;
        if(state==NUM_ISSUE) for(int lane=0;lane<4;lane++) begin
            int index;
            index=int'(num_j_q)+4*int'(num_group_q)+lane;
            if(4*int'(num_group_q)+lane<=16) begin
                ram_re[index%4]=1; ram_address[index%4]=3'(index/4);
            end
        end
        if(num_pending_q) for(int lane=0;lane<4;lane++)
            if(4*int'(num_tag_group_q)+lane<=16) begin
                mul_a[8*lane +:8]=q_cache[num_tag_j_q];
                mul_b[8*lane +:8]=polynomial[4*int'(num_tag_group_q)+lane];
            end
        if(state==DIV_HEAD) begin ram_re[head_index[1:0]]=1; ram_address[head_index[1:0]]=head_index[4:2]; end
        if(state==DIV_RATIO) begin mul_a[7:0]=ram_data[head_index[1:0]]; mul_b[7:0]=reciprocal_q; end
        if(state==DIV_READ || state==DIV_APPLY) for(int lane=0;lane<4;lane++) begin
            int i,index;
            i=int'(degree_q)-1-4*int'(group_q)-lane;
            index=int'(power_q)+i;
            if(i>=0) begin
                if(state==DIV_READ) begin ram_re[index%4]=1; ram_address[index%4]=3'(index/4); end
                else begin mul_a[8*lane +:8]=factor_q; mul_b[8*lane +:8]=e_cache[i]; end
            end
        end
        if((PIPELINED_DIVISION && state==DIV_RATIO) || state==PIPE_RUN) begin
            int request_power,request_group;
            request_power=int'(power_q); request_group=0;
            if(state==PIPE_RUN) begin
                request_group=int'(group_q)+1;
                if(group_q==3) begin request_group=0; request_power=int'(power_q)-1; end
                for(int lane=0;lane<4;lane++) begin
                    int i;
                    i=int'(degree_q)-1-4*int'(group_q)-lane;
                    if(group_q==3 && lane==3) begin
                        mul_a[8*lane +:8]=power_q!=0 ? next_lead_q : 8'd0;
                        mul_b[8*lane +:8]=reciprocal_q;
                    end else begin
                        mul_a[8*lane +:8]=factor_q;
                        mul_b[8*lane +:8]=i>=0 ? e_cache[i] : 8'd0;
                    end
                end
            end
            if(request_power>=0) begin
                for(int lane=0;lane<4;lane++) begin
                    int i,index;
                    i=int'(degree_q)-1-4*request_group-lane; index=request_power+i;
                    if(i>=0 && !(request_group==3 && lane==3)) begin
                        ram_re[index%4]=1; ram_address[index%4]=3'(index/4);
                    end
                end
                if(degree_q==0 && request_group==0 && request_power>0) begin
                    ram_re[(request_power-1)%4]=1; ram_address[(request_power-1)%4]=3'((request_power-1)/4);
                end
            end
        end
        if(state==REM_READ || (state==REM_CHECK && group_q!=3)) begin
            ram_re=15;
            for(int b=0;b<4;b++) ram_address[b]=state==REM_READ ? 3'd0 : {1'b0,group_q}+3'd1;
        end
        if(state==OUT_HORNER) for(int lane=0;lane<4;lane++) begin
            mul_a[8*lane +:8]=accumulator_q[lane];
            mul_b[8*lane +:8]=output_metadata[4*int'(out_group_q)+lane][15:8];
        end
        if(state==OUT_SCALE) for(int lane=0;lane<4;lane++) begin
            mul_a[8*lane +:8]=accumulator_q[lane]^anchor_data[8*lane +:8];
            mul_b[8*lane +:8]=output_metadata[4*int'(out_group_q)+lane][7:0];
        end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state<=IDLE; done<=0; wb_we_q<=0; num_pending_q<=0; num_last_q<=0; load_pending_q<=0;
        end else begin
            done<=0; wb_we_q<=0;
            num_pending_q<=state==NUM_ISSUE;
            num_last_q<=num_pending_q && num_tag_j_q==14 && num_tag_group_q==4;
            load_pending_q<=coefficient_read;
            if(coefficient_read) load_tag_q<=load_issue_q;
            if(coefficient_valid && load_pending_q) begin
                q_cache[load_tag_q]<=loaded_q; e_cache[load_tag_q]<=loaded_e;
                if(loaded_e!=0) begin degree_q<=load_tag_q; e_nonzero_q<=1; end
                if(load_tag_q==15 && loaded_q!=0) bad_q<=1;
            end
            if(state==NUM_ISSUE) begin num_tag_j_q<=num_j_q; num_tag_group_q<=num_group_q; end
            if(num_pending_q) for(int lane=0;lane<4;lane++) begin
                int index;
                logic [7:0] value;
                index=int'(num_tag_j_q)+4*int'(num_tag_group_q)+lane;
                value=ram_data[index%4]^mul_product[8*lane +:8];
                if(4*int'(num_tag_group_q)+lane<=16) begin
                    wb_we_q[index%4]<=1; wb_address_q[index%4]<=3'(index/4); wb_data_q[index%4]<=value;
                    if(num_tag_j_q==14 && index>int'(degree_q)+15 && value!=0) bad_q<=1;
                end
            end
            if(init) begin
                state<=CLEAR; clear_row_q<=0; wb_we_q<=0; num_pending_q<=0; num_last_q<=0;
            end else case(state)
                CLEAR: if(clear_row_q==7) state<=WAIT_START; else clear_row_q<=clear_row_q+1'b1;
                WAIT_START: if(start) begin
                    winner_q<=winner_row; degree_q<=0; e_nonzero_q<=0; bad_q<=0;
                    load_issue_q<=0; message_q<=0; state<=LOAD;
                end
                LOAD: if(coefficient_read) begin
                    if(load_issue_q==15) state<=LOAD_DRAIN; else load_issue_q<=load_issue_q+1'b1;
                end
                LOAD_DRAIN: if(coefficient_valid && load_pending_q && load_tag_q==15) state<=LOAD_GUARD;
                LOAD_GUARD: begin
                    if(!e_nonzero_q) bad_q<=1;
                    num_j_q<=0; num_group_q<=0; state<=NUM_ISSUE;
                end
                NUM_ISSUE: if(num_group_q==4) begin
                    num_group_q<=0;
                    if(num_j_q==14) state<=NUM_DRAIN; else num_j_q<=num_j_q+1'b1;
                end else num_group_q<=num_group_q+1'b1;
                NUM_DRAIN: if(num_last_q) state<=DIV_INV;
                DIV_INV: begin reciprocal_q<=inverse_value; power_q<=15; group_q<=0; state<=DIV_HEAD; end
                DIV_HEAD: state<=DIV_RATIO;
                DIV_RATIO: begin
                    factor_q<=mul_product[7:0]; f_cache[power_q]<=mul_product[7:0];
                    state<=PIPELINED_DIVISION ? PIPE_RUN : DIV_CLEAR;
                end
                DIV_CLEAR: begin group_q<=0; state<=DIV_READ; end
                DIV_READ: state<=DIV_APPLY;
                DIV_APPLY: begin
                    for(int lane=0;lane<4;lane++) begin
                        int i,index;
                        i=int'(degree_q)-1-4*int'(group_q)-lane; index=int'(power_q)+i;
                        if(i>=0) begin
                            wb_we_q[index%4]<=1; wb_address_q[index%4]<=3'(index/4);
                            wb_data_q[index%4]<=ram_data[index%4]^mul_product[8*lane +:8];
                        end
                    end
                    state<=DIV_WAIT;
                end
                DIV_WAIT: if(group_q==3) state<=DIV_NEXT;
                    else begin group_q<=group_q+1'b1; state<=DIV_READ; end
                DIV_NEXT: if(power_q==0) begin group_q<=0; state<=REM_READ; end
                    else begin power_q<=power_q-1'b1; state<=DIV_HEAD; end
                PIPE_RUN: begin
                    if(degree_q==0 && group_q==0 && power_q>0)
                        next_lead_q<=ram_data[(int'(power_q)-1)%4];
                    for(int lane=0;lane<4;lane++) begin
                        int i,index;
                        logic [7:0] value;
                        i=int'(degree_q)-1-4*int'(group_q)-lane; index=int'(power_q)+i;
                        value=i>=0 ? ram_data[index%4]^mul_product[8*lane +:8] : 8'd0;
                        if(group_q==3 && lane==3) begin
                            wb_we_q[head_index[1:0]]<=1; wb_address_q[head_index[1:0]]<=head_index[4:2];
                            wb_data_q[head_index[1:0]]<=0;
                            if(power_q!=0) begin factor_q<=mul_product[31:24]; f_cache[power_q-1'b1]<=mul_product[31:24]; end
                        end else if(i>=0) begin
                            wb_we_q[index%4]<=1; wb_address_q[index%4]<=3'(index/4); wb_data_q[index%4]<=value;
                            if(group_q==0 && lane==0) next_lead_q<=value;
                        end
                    end
                    if(group_q==3) begin
                        group_q<=0;
                        if(power_q==0) state<=PIPE_DRAIN; else power_q<=power_q-1'b1;
                    end else group_q<=group_q+1'b1;
                end
                PIPE_DRAIN: begin group_q<=0; state<=REM_READ; end
                REM_READ: state<=REM_CHECK;
                REM_CHECK: begin
                    for(int bank=0;bank<4;bank++)
                        if(4*int'(group_q)+bank<int'(degree_q) && ram_data[bank]!=0) bad_q<=1;
                    if(group_q==3) begin out_group_q<=0; state<=OUT_READ; end
                    else group_q<=group_q+1'b1;
                end
                OUT_READ: if(anchor_ready) begin
                    for(int lane=0;lane<4;lane++) accumulator_q[lane]<=f_cache[15];
                    horner_k_q<=14; state<=OUT_HORNER;
                end
                OUT_HORNER: begin
                    for(int lane=0;lane<4;lane++) accumulator_q[lane]<=mul_product[8*lane +:8]^f_cache[horner_k_q];
                    if(horner_k_q==0) state<=OUT_SCALE; else horner_k_q<=horner_k_q-1'b1;
                end
                OUT_SCALE: begin
                    for(int lane=0;lane<4;lane++)
                        message_q[8*(4*int'(out_group_q)+lane) +:8]<=bad_q ? 8'd0 : mul_product[8*lane +:8];
                    if(out_group_q==3) state<=OUTPUT_WORD;
                    else begin out_group_q<=out_group_q+1'b1; state<=OUT_READ; end
                end
                OUTPUT_WORD: if(out_ready) begin state<=WAIT_START; done<=1; end
                default: ;
            endcase
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n) begin
        if(start) assert(state==WAIT_START) else $fatal(1,"recovery start before RAM clear");
        if(state==DIV_CLEAR || state==CLEAR) assert(wb_we_q==0) else $fatal(1,"R-bank write ownership");
        if(state==OUT_HORNER && horner_k_q==14) assert(anchor_valid) else $fatal(1,"missing anchor response");
    end
`endif
endmodule
