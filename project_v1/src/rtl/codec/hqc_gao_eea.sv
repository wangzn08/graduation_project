// Four-GF offline Gao control, EEA stage only. No message-recovery claim.
module hqc_gao_eea #(parameter MODULUS_FILE="",parameter bit EXTERNAL_ARITH=0) (
    input logic clk,rst_n,start,
    input logic load_valid,
    input logic [3:0] load_address,
    input logic [31:0] load_data,
    output wire load_ready,busy,done,
    input logic peek,
    input logic [3:0] peek_address,
    output logic peek_valid,
    output wire [31:0] peek_data,
    output logic [31:0] mul_a,mul_b,
    input wire [31:0] mul_product,
    output wire [7:0] inverse_a,
    input wire [7:0] inverse_value
);
    typedef enum logic [3:0] {IDLE,LOAD,LOAD_DRAIN,SELECT_ROW,PREFIX,
        UPDATE_R,UPDATE_D,DRAIN,FINISHED} state_t;
    state_t state;
    (* rom_style="block" *) logic [31:0] modulus[0:15];
    logic [31:0] modulus_q,load_data_q;
    logic [3:0] load_tag_q,group_q,tag_group_q,prefix_tag_q;
    logic load_pending_q,prefix_pending_q,update_pending_q,tag_denominator_q;
    logic destination_q,source_q,active_q,selected_q;
    logic [4:0] shift_q;
    logic [5:0] slot_q;
    logic [1:0] prefix_q;
    logic drain_q;
    logic signed [6:0] degree_q[0:1],tracked_degree_q;
    logic [7:0] lead_q[0:1],tracked_lead_q,reciprocal_q,factor_q;
    wire choose_destination=degree_q[0]>=degree_q[1] ? 1'b0 : 1'b1;
    wire choose_source=!choose_destination;
    wire choose_active=degree_q[choose_source]>=31;
    wire [5:0] remainder_count=6'd46-(slot_q>>1);
    logic [3:0] read_enable[0:1],write_enable_q;
    logic [3:0] read_address[0:1][0:3],write_address_q[0:3];
    logic [7:0] write_data_q[0:3];
    logic write_set_q;
    wire [7:0] read_data[0:1][0:3];
    wire [31:0] products;
    wire [7:0] inverse_result;
    wire accept_load=load_valid && load_ready;
    assign load_ready=state==LOAD;
    assign busy=state!=IDLE && state!=FINISHED;
    assign done=state==FINISHED;
    assign inverse_a=lead_q[source_q]!=0 ? lead_q[source_q] : 8'd1;
    initial $readmemh(MODULUS_FILE,modulus);
    always_ff @(posedge clk) if(accept_load) modulus_q<=modulus[load_address];
    if(EXTERNAL_ARITH) begin : g_external
        assign products=mul_product;
        assign inverse_result=inverse_value;
    end else begin : g_local
        for(genvar lane=0;lane<4;lane++) begin : g_mul
            gf256_mul u_mul(.a(mul_a[8*lane +:8]),.b(mul_b[8*lane +:8]),.p(products[8*lane +:8]));
        end
        gf256_inv u_inverse(.a(inverse_a),.inv(inverse_result));
    end
    for(genvar set_id=0;set_id<2;set_id++) begin : g_set
        for(genvar bank=0;bank<4;bank++) begin : g_bank
            (* ram_style="distributed" *) logic [7:0] memory[0:15];
            logic [7:0] read_q;
            wire we=load_pending_q || (write_enable_q[bank] && write_set_q==set_id);
            wire [3:0] wa=load_pending_q ? load_tag_q : write_address_q[bank];
            wire [7:0] initial_value=set_id==0 ? modulus_q[8*bank +:8] :
                (load_tag_q<12 ? load_data_q[8*bank +:8] : (load_tag_q==12 && bank==0 ? 8'd1 : 8'd0));
            wire [7:0] wd=load_pending_q ? initial_value : write_data_q[bank];
            always_ff @(posedge clk) begin
                if(read_enable[set_id][bank]) read_q<=memory[read_address[set_id][bank]];
                if(we) memory[wa]<=wd;
            end
            assign read_data[set_id][bank]=read_q;
`ifndef SYNTHESIS
            always @(posedge clk) if(rst_n && we && read_enable[set_id][bank])
                assert(wa!=read_address[set_id][bank]) else $fatal(1,"Gao SDP read-first collision");
`endif
        end
    end
    for(genvar lane=0;lane<4;lane++) assign peek_data[8*lane +:8]=read_data[selected_q][lane];
    always_comb begin
        mul_a=0; mul_b=0;
        for(int set_id=0;set_id<2;set_id++) begin
            read_enable[set_id]=0;
            for(int bank=0;bank<4;bank++) read_address[set_id][bank]=0;
        end
        if(state==FINISHED && peek) begin
            read_enable[selected_q]=15;
            for(int bank=0;bank<4;bank++) read_address[selected_q][bank]=peek_address;
        end
        if(state==PREFIX) begin
            read_enable[destination_q]=15;
            for(int bank=0;bank<4;bank++) read_address[destination_q][bank]={2'b00,prefix_q};
            if(prefix_q==1) begin
                mul_a[7:0]=active_q ? lead_q[destination_q] : 8'd0;
                mul_b[7:0]=reciprocal_q;
            end
        end
        if(state==UPDATE_R || state==UPDATE_D) for(int lane=0;lane<4;lane++) begin
            int i,j,base,limit;
            i=4*int'(group_q)+lane;
            base=state==UPDATE_D ? 48 : 0;
            limit=state==UPDATE_D ? 16 : 47;
            j=i+int'(shift_q);
            if(state==UPDATE_D || i<int'(remainder_count)) begin
                read_enable[source_q][lane]=1;
                read_address[source_q][lane]=4'((base+i)/4);
                if(j<limit) begin
                    read_enable[destination_q][j%4]=1;
                    read_address[destination_q][j%4]=4'((base+j)/4);
                end
            end
        end
        if(update_pending_q) for(int lane=0;lane<4;lane++) begin
            int i;
            i=4*int'(tag_group_q)+lane;
            if(tag_denominator_q || i<int'(remainder_count)) begin
                mul_a[8*lane +:8]=factor_q;
                mul_b[8*lane +:8]=read_data[source_q][lane];
            end
        end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state<=IDLE; load_pending_q<=0; prefix_pending_q<=0;
            update_pending_q<=0; write_enable_q<=0; peek_valid<=0;
        end else begin
            load_pending_q<=accept_load;
            if(accept_load) begin load_tag_q<=load_address; load_data_q<=load_data; end
            prefix_pending_q<=state==PREFIX;
            if(state==PREFIX) prefix_tag_q<={2'b00,prefix_q};
            update_pending_q<=state==UPDATE_R || state==UPDATE_D;
            if(state==UPDATE_R || state==UPDATE_D) begin
                tag_group_q<=group_q; tag_denominator_q<=state==UPDATE_D;
            end
            write_enable_q<=0;
            peek_valid<=state==FINISHED && peek;
            if(prefix_pending_q && active_q) for(int lane=0;lane<4;lane++) begin
                int index;
                index=4*int'(prefix_tag_q)+lane;
                if(index<int'(shift_q) && read_data[destination_q][lane]!=0 && index>int'(tracked_degree_q)) begin
                    tracked_degree_q<=7'(index); tracked_lead_q<=read_data[destination_q][lane];
                end
            end
            if(update_pending_q) begin
                write_set_q<=destination_q;
                for(int lane=0;lane<4;lane++) begin
                    int i,j,base,limit;
                    logic [7:0] value;
                    i=4*int'(tag_group_q)+lane; j=i+int'(shift_q);
                    base=tag_denominator_q ? 48 : 0;
                    limit=tag_denominator_q ? 16 : 47;
                    value=read_data[destination_q][j%4]^products[8*lane +:8];
                    if((tag_denominator_q || i<int'(remainder_count)) && j<limit) begin
                        write_enable_q[j%4]<=1; write_address_q[j%4]<=4'((base+j)/4); write_data_q[j%4]<=value;
                        if(!tag_denominator_q && active_q && value!=0 && j>int'(tracked_degree_q)) begin
                            tracked_degree_q<=7'(j); tracked_lead_q<=value;
                        end
                    end
                end
            end
            case(state)
                IDLE,FINISHED: if(start) begin
                    degree_q[0]<=46; lead_q[0]<=1; degree_q[1]<=-1; lead_q[1]<=0;
                    slot_q<=0; state<=LOAD;
                    load_pending_q<=0; prefix_pending_q<=0; update_pending_q<=0; write_enable_q<=0;
                end
                LOAD: if(accept_load) begin
                    if(load_address<12) for(int lane=0;lane<4;lane++)
                        if(load_data[8*lane +:8]!=0 && 4*int'(load_address)+lane<47) begin
                            degree_q[1]<=7'(4*int'(load_address)+lane); lead_q[1]<=load_data[8*lane +:8];
                        end
                    if(load_address==15) state<=LOAD_DRAIN;
                end
                LOAD_DRAIN: if(load_pending_q && load_tag_q==15) state<=SELECT_ROW;
                SELECT_ROW: if(slot_q==30) begin selected_q<=choose_source; state<=FINISHED; end
                    else begin
                        destination_q<=choose_destination; source_q<=choose_source; active_q<=choose_active;
                        shift_q<=choose_active ? 5'(degree_q[choose_destination]-degree_q[choose_source]) : 5'd0;
                        tracked_degree_q<=choose_active ? -7'sd1 : degree_q[choose_destination];
                        tracked_lead_q<=choose_active ? 8'd0 : lead_q[choose_destination];
                        prefix_q<=0; state<=PREFIX;
                    end
                PREFIX: begin
                    if(prefix_q==0) reciprocal_q<=inverse_result;
                    if(prefix_q==1) factor_q<=products[7:0];
                    if(prefix_q==3) begin group_q<=0; state<=UPDATE_R; end
                    else prefix_q<=prefix_q+1'b1;
                end
                UPDATE_R: if(4*(int'(group_q)+1)>=int'(remainder_count)) begin group_q<=0; state<=UPDATE_D; end
                    else group_q<=group_q+1'b1;
                UPDATE_D: if(group_q==3) begin drain_q<=0; state<=DRAIN; end
                    else group_q<=group_q+1'b1;
                DRAIN: if(drain_q) begin
                    degree_q[destination_q]<=tracked_degree_q; lead_q[destination_q]<=tracked_lead_q;
                    slot_q<=slot_q+1'b1; state<=SELECT_ROW;
                end else drain_q<=1;
                default: state<=IDLE;
            endcase
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n) begin
        if(load_valid && load_ready) assert(!write_enable_q) else $fatal(1,"Gao load/write ownership");
        if(state==SELECT_ROW && slot_q<30 && choose_active)
            begin
                assert(degree_q[choose_destination]-degree_q[choose_source]<=15) else $fatal(1,"Gao shift envelope");
                assert(degree_q[choose_source]<$signed({1'b0,remainder_count})) else $fatal(1,"Gao public source envelope");
            end
        if(update_pending_q) for(int lane=0;lane<4;lane++) begin
            int i,j,limit;
            i=4*int'(tag_group_q)+lane; j=i+int'(shift_q); limit=tag_denominator_q ? 16 : 47;
            if((tag_denominator_q || i<int'(remainder_count)) && j>=limit)
                assert(products[8*lane +:8]==0) else $fatal(1,"Gao discarded nonzero product");
        end
    end
`endif
endmodule
