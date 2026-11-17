// Experimental direct-form recovery; four external products, one inverse.
// Q/E/F use private narrow banks. N is a single sequential SDP workspace.
module hqc_wb_recover_store4 #(
    parameter POLYNOMIAL_FILE="",parameter OUTPUT_METADATA_FILE=""
) (
    input logic clk,rst_n,init,start,winner_row,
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
    output wire ready,
    output wire [3:0] rf_re[0:1],
    output wire [3:0] rf_ra[0:1][0:3],
    output wire [3:0] rf_we,
    output wire [3:0] rf_wa[0:3],
    output wire [7:0] rf_wd,
    input wire [15:0] rf_rd[0:1][0:3],
    input wire [4:0] row_bound
);
    typedef enum logic [3:0] {IDLE,WAIT_START,LOAD,LOAD_DRAIN,LOAD_GUARD,
        NUM_ISSUE,NUM_DRAIN,Q_FACTOR,Q_MAC,R_MAC,OUT_READ,OUT_HORNER,
        OUT_SCALE,OUTPUT_WORD} state_t;
    state_t state;
    logic [7:0] polynomial[0:16];
    logic [15:0] metadata[0:15];
    (* rom_style="distributed" *) logic [14:0] num_jobs[0:75],rem_jobs[0:35];
    initial begin : init_roms
        int address,first,last;
        logic [3:0] mask;
        $readmemh(POLYNOMIAL_FILE,polynomial);
        $readmemh(OUTPUT_METADATA_FILE,metadata);
        address=0;
        for(int k=30;k>=0;k--) begin
            first=k>16 ? k-16 : 0; last=k<14 ? k : 14;
            for(int base=first;base<=last;base+=4) begin
                mask=0;
                for(int lane=0;lane<4;lane++) mask[lane]=base+lane<=last;
                num_jobs[address]={5'(k),4'(base),mask,1'(base==first),1'(base+4>last)};
                address++;
            end
        end
        address=0;
        for(int k=0;k<15;k++) for(int base=0;base<=k;base+=4) begin
            mask=0;
            for(int lane=0;lane<4;lane++) mask[lane]=base+lane<=k;
            rem_jobs[address]={5'(k),4'(base),mask,1'(base==0),1'(base+4>k)};
            address++;
        end
    end
    logic winner_q,bad_q,e_nonzero_q;
    logic [3:0] load_issue_q,load_tag_q,degree_q,power_q,horner_q;
    logic load_pending_q;
    logic [7:0] leading_e_q,reciprocal_q,accumulator_q,f_head_q;
    logic [7:0] output_acc_q[0:3];
    logic [15:0] metadata_q[0:3];
    logic [127:0] message_q;
    logic [6:0] num_issue_q;
    logic [5:0] rem_issue_q;
    logic num_pending_q,quot_pending_q,rem_pending_q;
    logic [14:0] num_tag_q,rem_tag_q;
    logic [3:0] num_valid_q,quot_valid_q,quot_e_valid_q;
    logic quot_first_q,quot_last_q,quot_issue_done_q;
    logic [1:0] quot_issue_group_q,out_group_q;
    logic [1:0] e_top_row_q[0:3];
    logic [3:0] e_top_valid_q,quot_e_bank_valid;
    logic [4:0] quot_base,rem_span;
    logic rem_check_q;
    logic [4:0] rem_check_column_q;
    logic [3:0] cache_re[0:2];
    logic [1:0] cache_ra[0:2][0:3];
    wire [7:0] cache_data[0:2][0:3];
    logic [3:0] a_re;
    logic [2:0] a_ra[0:3];
    logic [7:0] a_data[0:3];
    logic n_re,n_we_q;
    logic [4:0] n_ra,n_wa_q;
    logic [7:0] n_wd_q,n_data;
    logic num_request,quot_request,rem_request;
    logic [14:0] num_request_job,rem_request_job;
    logic [3:0] num_request_valid,quot_request_valid,quot_request_e_valid;
    logic [3:0] quot_request_power;
    logic [1:0] quot_request_group;
    logic quot_request_last;
    wire [7:0] loaded_q=winner_q ? coefficient_data[23:16] : coefficient_data[7:0];
    wire [7:0] loaded_e=winner_q ? coefficient_data[31:24] : coefficient_data[15:8];
    wire load_request=state==LOAD;
    wire load_response=load_pending_q;
    wire [15:0] load_word[0:3];
    wire [7:0] dot=mul_product[7:0]^mul_product[15:8]^mul_product[23:16]^mul_product[31:24];
    wire [7:0] num_value=(num_tag_q[1] ? 8'd0 : accumulator_q)^dot;
    wire [7:0] quot_value=(quot_first_q ? n_data : accumulator_q)^dot;
    wire [7:0] rem_value=(rem_tag_q[1] ? n_data : accumulator_q)^dot;
    assign ready=state==WAIT_START;
    assign coefficient_read=1'b0;
    assign coefficient_address={1'b0,load_issue_q};
    assign anchor_read=state==OUT_READ && anchor_ready;
    assign anchor_base=5'd14+{1'b0,out_group_q,2'b00};
    assign inverse_a=e_nonzero_q ? leading_e_q : 8'd1;
    assign message=message_q;
    assign out_valid=state==OUTPUT_WORD;
    assign uncorrectable=out_valid && bad_q;
    assign rf_wd=mul_product[7:0];
    for(genvar bank=0;bank<4;bank++) begin : g_shared
        logic forward_q;
        logic [7:0] forward_data_q;
        logic zero_q[0:1];
        assign rf_re[0][bank]=load_request || cache_re[0][bank] || cache_re[2][bank];
        assign rf_ra[0][bank]=load_request ? {winner_q,1'b0,load_issue_q[1:0]}:
            (cache_re[0][bank] ? {winner_q,1'b0,cache_ra[0][bank]}:{!winner_q,1'b0,cache_ra[2][bank]});
        assign rf_re[1][bank]=cache_re[1][bank];
        assign rf_ra[1][bank]={winner_q,1'b0,cache_ra[1][bank]};
        assign rf_we[bank]=state==Q_FACTOR && power_q[1:0]==2'(bank);
        assign rf_wa[bank]={!winner_q,1'b0,power_q[3:2]};
        assign load_word[bank]=zero_q[0] ? 16'd0:rf_rd[0][bank];
        assign cache_data[0][bank]=zero_q[0] ? 8'd0:rf_rd[0][bank][7:0];
        assign cache_data[1][bank]=zero_q[1] ? 8'd0:rf_rd[1][bank][15:8];
        assign cache_data[2][bank]=forward_q ? forward_data_q:rf_rd[0][bank][7:0];
        always_ff @(posedge clk) begin
            if(rf_re[0][bank]) zero_q[0]<=(load_request || cache_re[0][bank]) && {rf_ra[0][bank][2:0],2'(bank)}>row_bound;
            if(rf_re[1][bank]) zero_q[1]<={rf_ra[1][bank][2:0],2'(bank)}>row_bound;
            forward_q<=rf_we[bank];
            if(rf_we[bank]) forward_data_q<=rf_wd;
        end
`ifndef SYNTHESIS
        always @(posedge clk) if(rst_n) begin
            assert(!(cache_re[0][bank] && cache_re[2][bank])) else $fatal(1,"Q/F shared port collision");
            if(rf_we[bank]) assert(rf_re[0][bank] && rf_ra[0][bank]==rf_wa[bank]) else $fatal(1,"F forwarding invariant");
        end
`endif
    end
    for(genvar bank=0;bank<4;bank++) begin : g_a
        always_ff @(posedge clk) if(a_re[bank]) a_data[bank]<=polynomial[4*int'(a_ra[bank])+bank];
    end
    (* ram_style="distributed" *) logic [7:0] numerator[0:31];
    always_ff @(posedge clk) begin
        if(n_re) n_data<=numerator[n_ra];
        if(n_we_q) numerator[n_wa_q]<=n_wd_q;
        if(anchor_read) for(int lane=0;lane<4;lane++) metadata_q[lane]<=metadata[4*int'(out_group_q)+lane];
    end
    always_comb begin
        num_request=state==NUM_ISSUE;
        num_request_job=num_request ? num_jobs[num_issue_q] : 15'd0;
        quot_request=(state==Q_FACTOR && power_q!=0) || (state==Q_MAC && !quot_issue_done_q);
        quot_request_power=state==Q_FACTOR ? power_q-1'b1 : power_q;
        quot_request_group=state==Q_FACTOR ? 2'd0 : quot_issue_group_q;
        quot_base={1'b0,quot_request_power}+5'd1+{1'b0,quot_request_group,2'b00};
        quot_request_last=quot_base>=12;
        rem_request=(state==Q_FACTOR && power_q==0) || (state==R_MAC && rem_issue_q<36);
        rem_request_job=rem_request ? rem_jobs[state==Q_FACTOR ? 6'd0 : rem_issue_q] : 15'd0;
        rem_span=rem_request_job[14:10]-{1'b0,rem_request_job[9:6]};
        num_request_valid=0; quot_request_valid=0; quot_request_e_valid=0;
        a_re=0; n_re=0; n_ra=0;
        for(int kind=0;kind<3;kind++) begin
            cache_re[kind]=0;
            for(int bank=0;bank<4;bank++) cache_ra[kind][bank]=0;
        end
        for(int bank=0;bank<4;bank++) a_ra[bank]=0;
        for(int bank=0;bank<4;bank++) quot_e_bank_valid[bank]=e_top_valid_q[bank] && e_top_row_q[bank]>=quot_request_group;
        for(int bank=0;bank<4;bank++) begin
            int j,i,base,rotation;
            logic [2:0] f_row;
            logic [1:0] paired_e_bank;
            f_row=quot_base[4:2]+(2'(bank)<quot_base[1:0] ? 3'd1 : 3'd0);
            paired_e_bank=degree_q[1:0]+quot_request_power[1:0]-2'(bank);
            if(num_request) begin
                base=int'(num_request_job[9:6]); rotation=(bank-(base%4)+4)%4;
                j=base+rotation; i=int'(num_request_job[14:10])-j;
                if(num_request_job[2+rotation]) begin
                    num_request_valid[bank]=1;
                    cache_re[0][bank]=1; cache_ra[0][bank]=2'(j/4);
                    a_re[i%4]=1; a_ra[i%4]=3'(i/4);
                end
            end
            if(quot_request) begin
                if(!f_row[2]) begin
                    quot_request_valid[bank]=1;
                    cache_re[2][bank]=1; cache_ra[2][bank]=f_row[1:0];
                    quot_request_e_valid[bank]=quot_e_bank_valid[paired_e_bank];
                end
            end
            if(rem_request && rem_request_job[2+bank]) begin
                j=int'(rem_request_job[9:6])+bank;
                cache_re[2][bank]=1; cache_ra[2][bank]=2'(j/4);
            end
        end
        for(int bank=0;bank<4;bank++) begin
            if(quot_request && quot_e_bank_valid[bank]) begin
                cache_re[1][bank]=1; cache_ra[1][bank]=e_top_row_q[bank]-quot_request_group;
            end else if(rem_request && rem_span>=5'(bank)) begin
                cache_re[1][bank]=1;
                cache_ra[1][bank]=rem_span[3:2]-(2'(bank)>rem_span[1:0] ? 2'd1 : 2'd0);
            end
        end
        if(state==NUM_DRAIN && num_pending_q && num_tag_q[14:10]==0 && num_tag_q[0]) begin
            n_re=1; n_ra={1'b0,degree_q}+5'd15;
        end
        if(state==Q_FACTOR && power_q!=0) begin n_re=1; n_ra={1'b0,degree_q}+{1'b0,power_q}-1'b1; end
        if(rem_request && rem_request_job[1]) begin n_re=1; n_ra=rem_request_job[14:10]; end
        if(anchor_read) begin cache_re[2][2]=1; cache_ra[2][2]=3; end
        if(state==OUT_HORNER && horner_q!=0) begin
            cache_re[2][(int'(horner_q)-1)%4]=1;
            cache_ra[2][(int'(horner_q)-1)%4]=2'((int'(horner_q)-1)/4);
        end
        mul_a=0; mul_b=0;
        if(num_pending_q) for(int bank=0;bank<4;bank++) if(num_valid_q[bank]) begin
            mul_a[8*bank +:8]=cache_data[0][bank];
            mul_b[8*bank +:8]=a_data[2'(num_tag_q[11:10]-2'(bank))];
        end
        if(state==Q_MAC && quot_pending_q) for(int bank=0;bank<4;bank++) begin
            mul_a[8*bank +:8]=quot_e_valid_q[bank] ? cache_data[1][2'(degree_q[1:0]+power_q[1:0]-2'(bank))] : 8'd0;
            mul_b[8*bank +:8]=quot_valid_q[bank] ? cache_data[2][bank] : 8'd0;
        end
        if(state==R_MAC && rem_pending_q) for(int bank=0;bank<4;bank++) if(rem_tag_q[2+bank]) begin
            mul_a[8*bank +:8]=cache_data[1][2'(rem_tag_q[11:10]-2'(bank))];
            mul_b[8*bank +:8]=cache_data[2][bank];
        end
        if(state==Q_FACTOR) begin
            mul_a=0; mul_b=0;
            mul_a[7:0]=power_q==15 ? n_data : accumulator_q; mul_b[7:0]=reciprocal_q;
        end
        if(state==OUT_HORNER) for(int lane=0;lane<4;lane++) begin
            mul_a[8*lane +:8]=output_acc_q[lane]; mul_b[8*lane +:8]=metadata_q[lane][15:8];
        end
        if(state==OUT_SCALE) for(int lane=0;lane<4;lane++) begin
            mul_a[8*lane +:8]=output_acc_q[lane]^anchor_data[8*lane +:8]; mul_b[8*lane +:8]=metadata_q[lane][7:0];
        end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state<=IDLE; done<=0; load_pending_q<=0; num_pending_q<=0;
            quot_pending_q<=0; rem_pending_q<=0; n_we_q<=0; rem_check_q<=0;
        end else begin
            done<=0; n_we_q<=0; rem_check_q<=0;
            load_pending_q<=load_request;
            if(load_request) load_tag_q<=load_issue_q;
            if(load_response) begin
                for(int bank=0;bank<4;bank++) begin
                    if(load_word[bank][15:8]!=0) begin
                        degree_q<={load_tag_q[1:0],2'(bank)};
                        leading_e_q<=load_word[bank][15:8]; e_nonzero_q<=1;
                    end
                    if(load_tag_q==3 && bank==3 && load_word[bank][7:0]!=0) bad_q<=1;
                end
            end
            num_pending_q<=num_request;
            if(num_request) begin num_tag_q<=num_request_job; num_valid_q<=num_request_valid; end
            quot_pending_q<=quot_request;
            if(quot_request) begin
                quot_valid_q<=quot_request_valid; quot_e_valid_q<=quot_request_e_valid;
                quot_first_q<=quot_request_group==0; quot_last_q<=quot_request_last;
            end
            rem_pending_q<=rem_request;
            if(rem_request) rem_tag_q<=rem_request_job;
            if(num_pending_q) begin
                accumulator_q<=num_value;
                if(num_tag_q[0]) begin n_we_q<=1; n_wa_q<=num_tag_q[14:10]; n_wd_q<=num_value; end
            end
            if(n_we_q && n_wa_q>{1'b0,degree_q}+5'd15 && n_wd_q!=0) bad_q<=1;
            if(rem_check_q && rem_check_column_q<{1'b0,degree_q} && accumulator_q!=0) bad_q<=1;
            if(init) begin
                state<=WAIT_START; load_pending_q<=0; num_pending_q<=0;
                quot_pending_q<=0; rem_pending_q<=0; n_we_q<=0; rem_check_q<=0;
            end else case(state)
                WAIT_START: if(start) begin
                    winner_q<=winner_row; degree_q<=0; leading_e_q<=0; e_nonzero_q<=0; bad_q<=0;
                    message_q<=0; load_issue_q<=0; state<=LOAD;
                end
                LOAD: if(load_request) begin
                    if(load_issue_q==3) state<=LOAD_DRAIN; else load_issue_q<=load_issue_q+1'b1;
                end
                LOAD_DRAIN: if(load_response && load_tag_q==3) state<=LOAD_GUARD;
                LOAD_GUARD: begin
                    if(!e_nonzero_q) bad_q<=1;
                    for(int bank=0;bank<4;bank++) begin
                        e_top_valid_q[bank]<=int'(degree_q)>bank;
                        e_top_row_q[bank]<=degree_q[3:2]-(2'(bank)>=degree_q[1:0] ? 2'd1 : 2'd0);
                    end
                    reciprocal_q<=inverse_value; num_issue_q<=0; state<=NUM_ISSUE;
                end
                NUM_ISSUE: if(num_issue_q==75) state<=NUM_DRAIN; else num_issue_q<=num_issue_q+1'b1;
                NUM_DRAIN: if(num_pending_q && num_tag_q[14:10]==0 && num_tag_q[0]) begin power_q<=15; state<=Q_FACTOR; end
                Q_FACTOR: begin
                    if(power_q==15) f_head_q<=mul_product[7:0];
                    if(power_q!=0) begin
                        power_q<=power_q-1'b1; quot_issue_group_q<=1;
                        quot_issue_done_q<=quot_request_last; state<=Q_MAC;
                    end else begin rem_issue_q<=1; state<=R_MAC; end
                end
                Q_MAC: begin
                    if(quot_request) begin
                        if(quot_request_last) quot_issue_done_q<=1;
                        else quot_issue_group_q<=quot_issue_group_q+1'b1;
                    end
                    if(quot_pending_q) begin accumulator_q<=quot_value; if(quot_last_q) state<=Q_FACTOR; end
                end
                R_MAC: begin
                    if(rem_request) rem_issue_q<=rem_issue_q+1'b1;
                    if(rem_pending_q) begin
                        accumulator_q<=rem_value;
                        if(rem_tag_q[0]) begin rem_check_q<=1; rem_check_column_q<=rem_tag_q[14:10]; end
                        if(rem_tag_q[14:10]==14 && rem_tag_q[0]) begin out_group_q<=0; state<=OUT_READ; end
                    end
                end
                OUT_READ: if(anchor_ready) begin
                    for(int lane=0;lane<4;lane++) output_acc_q[lane]<=f_head_q;
                    horner_q<=14; state<=OUT_HORNER;
                end
                OUT_HORNER: begin
                    for(int lane=0;lane<4;lane++) output_acc_q[lane]<=mul_product[8*lane +:8]^cache_data[2][horner_q[1:0]];
                    if(horner_q==0) state<=OUT_SCALE; else horner_q<=horner_q-1'b1;
                end
                OUT_SCALE: begin
                    for(int lane=0;lane<4;lane++) message_q[8*(4*int'(out_group_q)+lane) +:8]<=bad_q ? 8'd0 : mul_product[8*lane +:8];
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
        if(start) assert(state==WAIT_START) else $fatal(1,"direct recovery start ownership");
        if(n_we_q && n_re) assert(n_wa_q!=n_ra) else $fatal(1,"direct N RAM collision");
        if(num_pending_q || (state==Q_MAC && quot_pending_q) || (state==R_MAC && rem_pending_q))
            assert(!$isunknown(mul_product)) else $fatal(1,"direct recovery product X");
        if(state==OUT_HORNER && horner_q==14) assert(anchor_valid) else $fatal(1,"direct missing anchor response");
    end
`endif
endmodule
