// Experimental direct-form recovery; four external products, one inverse.
// Q/E/F use private narrow banks. N is a single sequential SDP workspace.
module hqc_wb_recover_scheduled #(
    parameter POLYNOMIAL_FILE="",parameter OUTPUT_METADATA_FILE=""
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    ,parameter bit SHARE_PREFIX_ROM=0
`endif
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
    output wire ready
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    ,input wire [31:0] shared_prefix_address,
    input wire shared_prefix_enable,shared_prefix_real,recover_owner,
    output wire [63:0] shared_prefix_coefficient
`endif
);
    // Explicit state bits prevent fallback to a binary control decoder.
    typedef enum logic [13:0] {
        IDLE=14'b00000000000001,
        WAIT_START=14'b00000000000010,
        LOAD=14'b00000000000100,
        LOAD_DRAIN=14'b00000000001000,
        LOAD_GUARD=14'b00000000010000,
        NUM_ISSUE=14'b00000000100000,
        NUM_DRAIN=14'b00000001000000,
        Q_FACTOR=14'b00000010000000,
        Q_MAC=14'b00000100000000,
        R_MAC=14'b00001000000000,
        OUT_READ=14'b00010000000000,
        OUT_HORNER=14'b00100000000000,
        OUT_SCALE=14'b01000000000000,
        OUTPUT_WORD=14'b10000000000000
    } state_t;
    (* fsm_encoding="none" *) state_t state;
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
`ifdef HQC_DECODE_RS_OPERAND_SHARE
    wire output_eval=state[11] || state[12];
    wire [31:0] output_a,output_b;
    for(genvar lane=0;lane<4;lane++) begin : g_output_operands
        assign output_a[8*lane +:8]=(output_acc_q[lane] & {8{output_eval}}) ^
            (anchor_data[8*lane +:8] & {8{state[12]}});
        assign output_b[8*lane +:8]=(state[12] ? metadata_q[lane][7:0] : metadata_q[lane][15:8]) &
            {8{output_eval}};
`ifndef SYNTHESIS
        always @(posedge clk) if(rst_n) begin
            assert(output_a[8*lane +:8] ===
                (state[11] ? output_acc_q[lane] :
                    (state[12] ? output_acc_q[lane]^anchor_data[8*lane +:8] : 8'd0)))
                else $fatal(1,"Shared output A changed");
            assert(output_b[8*lane +:8] ===
                (state[11] ? metadata_q[lane][15:8] : (state[12] ? metadata_q[lane][7:0] : 8'd0)))
                else $fatal(1,"Shared output B changed");
        end
`endif
    end
`endif
    logic [127:0] message_q;
    logic [6:0] num_issue_q;
    logic [5:0] rem_issue_q;
    logic num_pending_q,quot_pending_q,rem_pending_q;
    logic [14:0] num_tag_q,rem_tag_q;
    logic [3:0] num_valid_q,quot_valid_q,quot_e_valid_q;
`ifdef HQC_DECODE_GF_ENABLE
    wire [3:0] num_product_active=num_valid_q;
`else
    wire [3:0] num_product_active=num_valid_q & {4{num_pending_q}};
`endif
    logic quot_first_q,quot_last_q,quot_issue_done_q;
    logic [1:0] quot_issue_group_q,out_group_q,e_rotation_q;
`ifdef HQC_DECODE_SHARE_ROTATION
    logic [1:0] mac_rotation_q;
    logic [3:0] mac_e_valid_q,mac_f_valid_q;
    wire mac_active=(state[8] && quot_pending_q) || (state[9] && rem_pending_q);
`endif
    logic [1:0] e_top_row_q[0:3];
    logic [3:0] e_top_valid_q,quot_e_bank_valid;
    logic [4:0] quot_base,rem_span;
    logic rem_check_q;
    logic [4:0] rem_check_column_q;
    logic [3:0] cache_re[0:2];
    wire [7:0] horner_data[0:3];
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
    wire load_response=load_pending_q && coefficient_valid;
    wire [7:0] dot=mul_product[7:0]^mul_product[15:8]^mul_product[23:16]^mul_product[31:24];
    wire [7:0] num_value=(num_tag_q[1] ? 8'd0 : accumulator_q)^dot;
    wire [7:0] quot_value=(quot_first_q ? n_data : accumulator_q)^dot;
    wire num_acc_write=num_pending_q;
    wire quot_acc_write=state[8] && quot_pending_q;
    wire rem_acc_write=state[9] && rem_pending_q;
    wire acc_use_n=(quot_acc_write && quot_first_q) || (rem_acc_write && rem_tag_q[1]);
    wire acc_use_old=(num_acc_write && !num_tag_q[1]) ||
        (quot_acc_write && !quot_first_q) || (rem_acc_write && !rem_tag_q[1]);
    wire [7:0] accumulator_input=dot^({8{acc_use_n}}&n_data)^({8{acc_use_old}}&accumulator_q);
    wire [7:0] rem_value=(rem_tag_q[1] ? n_data : accumulator_q)^dot;
    assign ready=state[1];
    assign coefficient_read=state[2] && coefficient_ready;
    assign coefficient_address={1'b0,load_issue_q};
    assign anchor_read=state[10] && anchor_ready;
    assign anchor_base=5'd14+{1'b0,out_group_q,2'b00};
    assign inverse_a=load_response && loaded_e!=0 ? loaded_e:(e_nonzero_q ? leading_e_q:8'd1);
    assign message=message_q;
    assign out_valid=state[13];
    assign uncorrectable=out_valid && bad_q;
    wire [46:0] num_word;
    wire [34:0] rem_word;
    wire [31:0] quot_word;
    // Q is dead once N is complete. Descending quotient recovery overwrites
    // exactly those same four banks with F, rather than allocating a third set.
    for(genvar kind=0;kind<2;kind++) begin : g_cache
        for(genvar bank=0;bank<4;bank++) begin : g_bank
            (* ram_style="distributed" *) logic [7:0] memory[0:3];
            logic [7:0] read_q;
            wire loading=load_response && load_tag_q[1:0]==2'(bank);
            wire factor=kind==0 && state[7] && power_q[1:0]==2'(bank);
            wire we=loading || factor;
            wire [1:0] wa=loading ? load_tag_q[3:2]:power_q[3:2];
            wire [7:0] wd=kind==1 ? loaded_e:(loading ? loaded_q:mul_product[7:0]);
            wire re=cache_re[kind][bank] || (kind==0 && cache_re[2][bank]);
            wire [1:0] ra=kind==0 && !cache_re[0][bank] ? cache_ra[2][bank]:cache_ra[kind][bank];
`ifdef HQC_RS_RECOVERY_ROW_DECODE
            // Decode each source in parallel instead of multiplexing an
            // address and then decoding it on the half-cycle read path.
            wire [3:0] row_select;
            wire [7:0] row_data[0:3];
`ifdef HQC_RS_RECOVERY_ANCHOR_PREFETCH
            // Only the handshake advances Horner. While it waits, this
            // read-only cache may repeatedly fetch the fixed first row.
            wire anchor_cache_request=state[10];
`else
            wire anchor_cache_request=anchor_read;
`endif
            for(genvar row=0;row<4;row++) begin : g_row
                localparam logic [1:0] ROW=2'(row);
                localparam logic [3:0] NEXT_HORNER=4'(4*row+bank+1);
                if(kind==0) begin : g_qf
                    assign row_select[row]=
                        (num_request && num_word[28+bank] && num_word[20+2*bank+:2]==ROW) ||
                        (quot_request && quot_word[28+bank] && quot_word[20+2*bank+:2]==ROW) ||
                        (rem_request && rem_request_job[2+bank] && rem_word[12+2*bank+:2]==ROW) ||
                        (bank==2 && row==3 && anchor_cache_request) ||
                        (state[11] && horner_q!=0 && horner_q==NEXT_HORNER);
                end else begin : g_e
                    assign row_select[row]=
                        (quot_request && quot_word[16+bank] && quot_word[8+2*bank+:2]==ROW) ||
                        (rem_request && rem_word[8+bank] && rem_word[2*bank+:2]==ROW);
                end
                assign row_data[row]={8{row_select[row]}} & memory[row];
            end
            wire [7:0] selected_data=row_data[0]|row_data[1]|row_data[2]|row_data[3];
            always_ff @(negedge clk) if(|row_select) read_q<=selected_data;
`ifndef SYNTHESIS
            if(kind==0 && bank==0) begin : g_sim_marker
                initial $display("RS RECOVERY ROW DECODE ACTIVE");
            end
            always @(negedge clk) if(rst_n) begin
                assert(row_select === (re ? (4'b0001 << ra) :
                    ((kind==0 && bank==2 && anchor_cache_request) ? 4'b1000 : 4'b0000)))
                    else $fatal(1,"Recovery row mismatch kind=%0d bank=%0d select=%b re=%b ra=%d",
                                kind,bank,row_select,re,ra);
                if(re) assert(selected_data === memory[ra])
                    else $fatal(1,"Recovery read mismatch kind=%0d bank=%0d",kind,bank);
            end
`ifdef HQC_RS_RECOVERY_ANCHOR_PREFETCH
            if(kind==0 && bank==2) begin : g_anchor_data_check
                always @(posedge clk) if(rst_n && state[11] && horner_q==14)
                    assert(read_q === memory[3])
                        else $fatal(1,"Recovery anchor row 3 not ready on consumption");
            end
`endif
`endif
`else
            always_ff @(negedge clk) if(re) read_q<=memory[ra];
`endif
            always_ff @(posedge clk) if(we) memory[wa]<=wd;
            assign cache_data[kind][bank]=read_q;
            if(kind==0) begin : g_f_bypass
                logic forward_q;
                logic [7:0] positive_hold_q;
                always_ff @(posedge clk) positive_hold_q<=cache_data[2][bank];
                assign horner_data[bank]=positive_hold_q;
                logic [7:0] forward_data_q;
                assign cache_data[2][bank]=forward_q ? forward_data_q:read_q;
                always_ff @(posedge clk) begin
                    forward_q<=factor;
                    if(factor) forward_data_q<=wd;
                end
`ifndef SYNTHESIS
                always @(posedge clk) if(rst_n) begin
                    assert(!(cache_re[0][bank] && cache_re[2][bank])) else $fatal(1,"Q/F port collision");
                    if(factor) assert(cache_re[2][bank] && cache_ra[2][bank]==wa) else $fatal(1,"Q/F overwrite prefetch mismatch");
                end
`endif
            end
        end
    end
    logic [6:0] num_prefetch_address;
    logic [5:0] rem_prefetch_address;
    logic [3:0] quot_prefetch_power;
    logic [1:0] quot_prefetch_group;
    wire factor_rem=state[7] && power_q==0;
    wire factor_quot=state[7] && power_q!=0;
    wire legacy_rem_request=factor_rem || (state[9] && rem_issue_q<36);
`ifdef HQC_DECODE_PREFETCH_CONTROL
    logic factor_rem_q,factor_quot_q,rem_issue_active_q;
    wire first_factor=state[6] && num_pending_q && num_tag_q[14:10]==0 && num_tag_q[0];
    wire next_factor=state[8] && quot_pending_q && quot_last_q;
    always_ff @(posedge clk) begin
        if(!rst_n || init) begin
            factor_rem_q<=0;
            factor_quot_q<=0;
            rem_issue_active_q<=0;
        end else begin
            factor_rem_q<=next_factor && power_q==0;
            factor_quot_q<=first_factor || (next_factor && power_q!=0);
            if(next_factor && power_q==0) rem_issue_active_q<=1;
            else if(state[9] && rem_issue_q==35) rem_issue_active_q<=0;
        end
    end
    wire factor_rem_issue=factor_rem_q;
    wire factor_quot_issue=factor_quot_q;
    wire selected_rem_request=rem_issue_active_q;
`else
    wire factor_rem_issue=factor_rem;
    wire factor_quot_issue=factor_quot;
    wire selected_rem_request=legacy_rem_request;
`endif
`ifdef HQC_DECODE_OVERLAY_EARLY_READ
    // Read the next-next ROM row while the response register captures next.
    wire num_drain_last=state[3] && load_response && load_tag_q==15;
    wire [6:0] early_num=state[5] && num_issue_q<74 ? num_issue_q+7'd2 :
        (num_drain_last ? 7'd1:7'd0);
    wire [5:0] early_rem=next_factor && power_q==0 ? 6'd1 :
        (factor_rem_issue ? 6'd2 : (state[9] && rem_issue_q<34 ? rem_issue_q+6'd2:6'd0));
    wire [8:0] recovery_early_address=(state[2] || state[3] || state[5]) ?
        {2'b00,early_num}:{3'b010,early_rem};
`endif
    wire [9:0] quot_prefetch_address={degree_q,quot_prefetch_power,quot_prefetch_group};
    hqc_recovery_schedule
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    #(.SHARE_PREFIX_ROM(SHARE_PREFIX_ROM))
`endif
    u_schedule(
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
        .shared_prefix_address,.shared_prefix_enable,.shared_prefix_real,.shared_prefix_coefficient,
        .recover_owner,.num_issue(num_request),.rst_n,
`ifdef HQC_DECODE_OVERLAY_REMAINDER
        .num_read_phase(state[3] || state[5]),.rem_issue(rem_request),
`ifdef HQC_DECODE_OVERLAY_EARLY_READ
        .recovery_early_address,
`endif
`endif
`endif
        .clk,.num_address(num_prefetch_address),
        .rem_address(rem_prefetch_address),.quot_address(quot_prefetch_address),
        .num_word,.rem_word,.quot_word);
    always_comb begin
        num_prefetch_address=state[5] && num_issue_q<75 ? num_issue_q+1'b1:7'd0;
        rem_prefetch_address=factor_rem_issue ? 6'd1:
            (state[9] && rem_issue_q<35 ? rem_issue_q+1'b1:6'd0);
        quot_prefetch_power=14; quot_prefetch_group=0;
        if(factor_quot_issue) begin
            quot_prefetch_power=power_q-1'b1; quot_prefetch_group=1;
        end
        if(state[8]) begin
            quot_prefetch_power=power_q; quot_prefetch_group=quot_issue_group_q+1'b1;
            if(quot_pending_q && quot_last_q) begin
                quot_prefetch_power=power_q-1'b1; quot_prefetch_group=0;
            end
        end
    end
    for(genvar bank=0;bank<4;bank++) begin : g_a
        always_ff @(posedge clk) if(num_request && num_word[28+bank])
            a_data[bank]<=polynomial[num_word[5*bank +:5]];
    end
    (* ram_style="distributed" *) logic [7:0] numerator[0:31];
    always_ff @(posedge clk) begin
        if(n_re) n_data<=numerator[n_ra];
        if(n_we_q) numerator[n_wa_q]<=n_wd_q;
        if(anchor_read) for(int lane=0;lane<4;lane++) metadata_q[lane]<=metadata[4*int'(out_group_q)+lane];
    end
    always_comb begin
        num_request=state[5];
        num_request_job=num_word[46:32];
        quot_request=factor_quot_issue || (state[8] && !quot_issue_done_q);
        quot_request_power=state[7] ? power_q-1'b1:power_q;
        quot_request_group=state[7] ? 2'd0:quot_issue_group_q;
        quot_request_last=quot_word[3];
        rem_request=selected_rem_request;
        rem_request_job=rem_word[34:20];
        num_request_valid=num_request ? num_word[31:28]:4'd0;
        quot_request_valid=quot_request ? quot_word[31:28]:4'd0;
        quot_request_e_valid=quot_request ? quot_word[7:4]:4'd0;
        a_re=0; n_re=0; n_ra=0;
        for(int kind=0;kind<3;kind++) begin
            cache_re[kind]=0;
            for(int bank=0;bank<4;bank++) cache_ra[kind][bank]=0;
        end
        for(int bank=0;bank<4;bank++) begin
            a_ra[bank]=0;
            if(num_request && num_word[28+bank]) begin
                cache_re[0][bank]=1; cache_ra[0][bank]=num_word[20+2*bank +:2];
            end
            if(quot_request) begin
                cache_re[2][bank]=quot_word[28+bank]; cache_ra[2][bank]=quot_word[20+2*bank +:2];
                cache_re[1][bank]=quot_word[16+bank]; cache_ra[1][bank]=quot_word[8+2*bank +:2];
            end
            if(rem_request) begin
                cache_re[2][bank]=rem_request_job[2+bank]; cache_ra[2][bank]=rem_word[12+2*bank +:2];
                cache_re[1][bank]=rem_word[8+bank]; cache_ra[1][bank]=rem_word[2*bank +:2];
            end
        end
        if(state[6] && num_pending_q && num_tag_q[14:10]==0 && num_tag_q[0]) begin
            n_re=1; n_ra={1'b0,degree_q}+5'd15;
        end
        if(factor_quot_issue) begin n_re=1; n_ra={1'b0,degree_q}+{1'b0,power_q}-1'b1; end
        if(rem_request && rem_request_job[1]) begin n_re=1; n_ra=rem_request_job[14:10]; end
        if(anchor_read) begin cache_re[2][2]=1; cache_ra[2][2]=3; end
        if(state[11] && horner_q!=0) begin
            cache_re[2][(int'(horner_q)-1)%4]=1;
            cache_ra[2][(int'(horner_q)-1)%4]=2'((int'(horner_q)-1)/4);
        end
        mul_a=0; mul_b=0;
        for(int bank=0;bank<4;bank++) if(num_product_active[bank]) begin
            mul_a[8*bank +:8]|=cache_data[0][bank];
            mul_b[8*bank +:8]|=a_data[bank];
        end
`ifdef HQC_DECODE_SHARE_ROTATION
`ifdef HQC_DECODE_MAC_PULSE
        for(int bank=0;bank<4;bank++) begin
`else
        if(mac_active) for(int bank=0;bank<4;bank++) begin
`endif
            if(mac_e_valid_q[bank]) mul_a[8*bank +:8]|=cache_data[1][2'(mac_rotation_q-2'(bank))];
            if(mac_f_valid_q[bank]) mul_b[8*bank +:8]|=cache_data[2][bank];
        end
`else
        if(state[8] && quot_pending_q) for(int bank=0;bank<4;bank++) begin
            mul_a[8*bank +:8]|=quot_e_valid_q[bank] ? cache_data[1][2'(e_rotation_q-2'(bank))] : 8'd0;
            mul_b[8*bank +:8]|=quot_valid_q[bank] ? cache_data[2][bank] : 8'd0;
        end
        if(state[9] && rem_pending_q) for(int bank=0;bank<4;bank++) if(rem_tag_q[2+bank]) begin
            mul_a[8*bank +:8]|=cache_data[1][2'(rem_tag_q[11:10]-2'(bank))];
            mul_b[8*bank +:8]|=cache_data[2][bank];
        end
`endif
        if(state[7]) begin
            mul_a[7:0]|=power_q==15 ? n_data : accumulator_q; mul_b[7:0]|=reciprocal_q;
        end
`ifdef HQC_DECODE_RS_OPERAND_SHARE
        mul_a|=output_a; mul_b|=output_b;
`else
        if(state[11]) for(int lane=0;lane<4;lane++) begin
            mul_a[8*lane +:8]|=output_acc_q[lane]; mul_b[8*lane +:8]|=metadata_q[lane][15:8];
        end
        if(state[12]) for(int lane=0;lane<4;lane++) begin
            mul_a[8*lane +:8]|=output_acc_q[lane]^anchor_data[8*lane +:8]; mul_b[8*lane +:8]|=metadata_q[lane][7:0];
        end
`endif
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state<=IDLE; done<=0; load_pending_q<=0; num_pending_q<=0;
            quot_pending_q<=0; rem_pending_q<=0; n_we_q<=0; rem_check_q<=0;
`ifdef HQC_DECODE_MAC_PULSE
            mac_e_valid_q<=0; mac_f_valid_q<=0;
`endif
`ifdef HQC_DECODE_GF_ENABLE
            num_valid_q<=0;
`endif
        end else begin
            done<=0; n_we_q<=0; rem_check_q<=0;
            if(num_acc_write || quot_acc_write || rem_acc_write) accumulator_q<=accumulator_input;
            load_pending_q<=coefficient_read;
            if(coefficient_read) load_tag_q<=load_issue_q;
            if(load_response) begin
                if(loaded_e!=0) begin degree_q<=load_tag_q; leading_e_q<=loaded_e; e_nonzero_q<=1; end
                if(load_tag_q==15 && loaded_q!=0) bad_q<=1;
            end
            num_pending_q<=num_request;
            if(num_request) num_tag_q<=num_request_job;
`ifdef HQC_DECODE_GF_ENABLE
            num_valid_q<=init ? 4'd0:num_request_valid;
`else
            if(num_request) num_valid_q<=num_request_valid;
`endif
            quot_pending_q<=quot_request;
            if(quot_request) begin
                quot_valid_q<=quot_request_valid; quot_e_valid_q<=quot_request_e_valid;
                quot_first_q<=quot_word[2]; quot_last_q<=quot_request_last; e_rotation_q<=quot_word[1:0];
            end
            rem_pending_q<=rem_request;
            if(rem_request) rem_tag_q<=rem_request_job;
`ifdef HQC_DECODE_SHARE_ROTATION
`ifdef HQC_DECODE_MAC_PULSE
            mac_e_valid_q<=init ? 4'd0 : (rem_request ? rem_request_job[5:2]:quot_request_e_valid);
            mac_f_valid_q<=init ? 4'd0 : (rem_request ? rem_request_job[5:2]:quot_request_valid);
            if(quot_request || rem_request)
                mac_rotation_q<=rem_request ? rem_request_job[11:10]:quot_word[1:0];
`else
            if(quot_request || rem_request) begin
                mac_rotation_q<=rem_request ? rem_request_job[11:10]:quot_word[1:0];
                mac_e_valid_q<=rem_request ? rem_request_job[5:2]:quot_request_e_valid;
                mac_f_valid_q<=rem_request ? rem_request_job[5:2]:quot_request_valid;
            end
`endif
`endif
            if(num_pending_q) begin
                if(num_tag_q[0]) begin n_we_q<=1; n_wa_q<=num_tag_q[14:10]; n_wd_q<=num_value; end
            end
            if(n_we_q && n_wa_q>{1'b0,degree_q}+5'd15 && n_wd_q!=0) bad_q<=1;
            if(rem_check_q && rem_check_column_q<{1'b0,degree_q} && accumulator_q!=0) bad_q<=1;
            if(init) begin
                state<=WAIT_START; load_pending_q<=0; num_pending_q<=0;
                quot_pending_q<=0; rem_pending_q<=0; n_we_q<=0; rem_check_q<=0;
            end else case(1'b1)
                state[1]: if(start) begin
                    winner_q<=winner_row; degree_q<=0; leading_e_q<=0; e_nonzero_q<=0; bad_q<=0;
                    message_q<=0; load_issue_q<=0; state<=LOAD;
                end
                state[2]: if(coefficient_read) begin
                    if(load_issue_q==15) state<=LOAD_DRAIN; else load_issue_q<=load_issue_q+1'b1;
                end
                state[3]: if(load_response && load_tag_q==15) begin
                    if(!e_nonzero_q && loaded_e==0) bad_q<=1;
                    reciprocal_q<=inverse_value; num_issue_q<=0; state<=NUM_ISSUE;
                end
                state[5]: if(num_issue_q==75) state<=NUM_DRAIN; else num_issue_q<=num_issue_q+1'b1;
                state[6]: if(num_pending_q && num_tag_q[14:10]==0 && num_tag_q[0]) begin power_q<=15; state<=Q_FACTOR; end
                state[7]: begin
                    if(power_q==15) f_head_q<=mul_product[7:0];
                    if(power_q!=0) begin
                        power_q<=power_q-1'b1; quot_issue_group_q<=1;
                        quot_issue_done_q<=quot_request_last; state<=Q_MAC;
                    end else begin rem_issue_q<=1; state<=R_MAC; end
                end
                state[8]: begin
                    if(quot_request) begin
                        if(quot_request_last) quot_issue_done_q<=1;
                        else quot_issue_group_q<=quot_issue_group_q+1'b1;
                    end
                    if(quot_pending_q && quot_last_q) state<=Q_FACTOR;
                end
                state[9]: begin
                    if(rem_request) rem_issue_q<=rem_issue_q+1'b1;
                    if(rem_pending_q) begin
                        if(rem_tag_q[0]) begin rem_check_q<=1; rem_check_column_q<=rem_tag_q[14:10]; end
                        if(rem_tag_q[14:10]==14 && rem_tag_q[0]) begin out_group_q<=0; state<=OUT_READ; end
                    end
                end
                state[10]: if(anchor_ready) begin
                    for(int lane=0;lane<4;lane++) output_acc_q[lane]<=f_head_q;
                    horner_q<=14; state<=OUT_HORNER;
                end
                state[11]: begin
                    for(int lane=0;lane<4;lane++) output_acc_q[lane]<=mul_product[8*lane +:8]^horner_data[horner_q[1:0]];
                    if(horner_q==0) state<=OUT_SCALE; else horner_q<=horner_q-1'b1;
                end
                state[12]: begin
                    for(int lane=0;lane<4;lane++) message_q[8*(4*int'(out_group_q)+lane) +:8]<=bad_q ? 8'd0 : mul_product[8*lane +:8];
                    if(out_group_q==3) state<=OUTPUT_WORD;
                    else begin out_group_q<=out_group_q+1'b1; state<=OUT_READ; end
                end
                state[13]: if(out_ready) begin state<=WAIT_START; done<=1; end
                default: ;
            endcase
        end
    end
`ifndef SYNTHESIS
    logic [9:0] quot_debug_tag_q;
    always @(posedge clk) quot_debug_tag_q<=quot_prefetch_address;
    always @(posedge clk) if(rst_n) begin
`ifdef HQC_DECODE_GF_ENABLE
        if(!num_pending_q) assert(num_product_active==0)
            else $fatal(1,"Numerator arithmetic enabled without issue");
`endif
`ifdef HQC_DECODE_PREFETCH_CONTROL
        assert({factor_rem_q,factor_quot_q,rem_issue_active_q}==
               {factor_rem,factor_quot,legacy_rem_request})
            else $fatal(1,"Lookahead changed a recovery issue edge");
`endif
        if(num_request) assert(num_request_job==num_jobs[num_issue_q]) else $fatal(1,"NUM schedule/tag mismatch");
        if(rem_request) assert(rem_request_job==rem_jobs[state[7] ? 0:rem_issue_q]) else $fatal(1,"REM schedule/tag mismatch");
        if(quot_request) assert(quot_debug_tag_q=={degree_q,quot_request_power,quot_request_group}) else $fatal(1,"QUOT schedule/tag mismatch");
        assert($onehot0({num_acc_write,quot_acc_write,rem_acc_write})) else $fatal(1,"Accumulator sources overlap");
        assert($onehot0({num_pending_q,state[8] && quot_pending_q,
            state[9] && rem_pending_q,state[7],state[11],state[12]}))
            else $fatal(1,"GF operand sources overlap");
        if(state[8]) assert(e_rotation_q==2'(degree_q[1:0]+power_q[1:0]))
            else $fatal(1,"Quotient E rotation predecode mismatch");
`ifdef HQC_DECODE_SHARE_ROTATION
        assert(!(quot_request && rem_request)) else $fatal(1,"MAC issue overlap");
`ifdef HQC_DECODE_MAC_PULSE
        if(!mac_active) assert({mac_e_valid_q,mac_f_valid_q}==0)
            else $fatal(1,"MAC lane enabled outside quotient or remainder issue");
`endif
        if(state[8] && quot_pending_q)
            assert({mac_rotation_q,mac_e_valid_q,mac_f_valid_q}=={e_rotation_q,quot_e_valid_q,quot_valid_q})
                else $fatal(1,"Shared quotient operand selection changed");
        if(state[9] && rem_pending_q)
            assert({mac_rotation_q,mac_e_valid_q,mac_f_valid_q}=={rem_tag_q[11:10],{2{rem_tag_q[5:2]}}})
                else $fatal(1,"Shared remainder operand selection changed");
`endif
        if(start) assert(state[1]) else $fatal(1,"direct recovery start ownership");
        if(n_we_q && n_re) assert(n_wa_q!=n_ra) else $fatal(1,"direct N RAM collision");
        if(num_pending_q || (state[8] && quot_pending_q) || (state[9] && rem_pending_q))
            assert(!$isunknown(mul_product)) else $fatal(1,"direct recovery product X");
        if(state[11] && horner_q==14) assert(anchor_valid) else $fatal(1,"direct missing anchor response");
    end
`endif
endmodule
