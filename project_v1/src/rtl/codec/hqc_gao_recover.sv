// Gao selected-row exact division and systematic output, shared arithmetic only.
// Load format matches EEA: R[0..46], padding byte, D[0..15].
module hqc_gao_recover #(parameter OUTPUT_METADATA_FILE="") (
    input logic clk,rst_n,start,
    input logic load_valid,
    input logic [3:0] load_address,
    input logic [31:0] load_data,
    output wire load_ready,busy,
    output logic [31:0] mul_a,mul_b,
    input wire [31:0] mul_product,
    output wire [7:0] inverse_a,
    input wire [7:0] inverse_value,
    output wire [127:0] message,
    output wire out_valid,
    input logic out_ready,
    output wire uncorrectable,
    output logic done
);
    typedef enum logic [3:0] {IDLE,LOAD,SETUP,HEAD,FACTOR,RUN,DRAIN,
        REM_READ,REM_CHECK,OUT_INIT,OUT_HORNER,OUT_SCALE,OUTPUT_WORD} state_t;
    state_t state;
    logic [15:0] metadata[0:15];
    initial $readmemh(OUTPUT_METADATA_FILE,metadata);
    logic [7:0] e_cache[0:15],f_cache[0:15],acc_q[0:3];
    logic [127:0] message_q;
    logic [3:0] degree_q,power_q,horner_q;
    logic signed [6:0] numerator_degree_q;
    logic e_nonzero_q,bad_q;
    logic [1:0] group_q,out_group_q;
    logic [7:0] reciprocal_q,factor_q,next_lead_q;
    logic [3:0] read_enable,write_enable_q;
    logic [2:0] read_address[0:3],write_address_q[0:3];
    logic [7:0] write_data_q[0:3];
    wire [7:0] read_data[0:3];
    wire accept_load=load_valid && load_ready;
    wire [4:0] head_index={1'b0,power_q}+{1'b0,degree_q};
    assign load_ready=state==LOAD;
    assign busy=state!=IDLE;
    assign inverse_a=e_nonzero_q ? e_cache[degree_q] : 8'd1;
    assign message=message_q;
    assign out_valid=state==OUTPUT_WORD;
    assign uncorrectable=out_valid && bad_q;
    for(genvar bank=0;bank<4;bank++) begin : g_r
        (* ram_style="distributed" *) logic [7:0] memory[0:7];
        logic [7:0] read_q,forward_data_q;
        logic forward_q;
        wire loading=accept_load && load_address<8;
        wire we=loading || write_enable_q[bank];
        wire [2:0] wa=loading ? load_address[2:0] : write_address_q[bank];
        wire [7:0] wd=loading ? load_data[8*bank +:8] : write_data_q[bank];
        assign read_data[bank]=forward_q ? forward_data_q : read_q;
        always_ff @(posedge clk) begin
            if(read_enable[bank]) read_q<=memory[read_address[bank]];
            forward_q<=read_enable[bank] && we && read_address[bank]==wa;
            if(read_enable[bank] && we && read_address[bank]==wa) forward_data_q<=wd;
            if(we) memory[wa]<=wd;
        end
    end
    always_comb begin
        read_enable=0; mul_a=0; mul_b=0;
        for(int bank=0;bank<4;bank++) read_address[bank]=0;
        if(state==HEAD) begin read_enable[head_index[1:0]]=1; read_address[head_index[1:0]]=head_index[4:2]; end
        if(state==FACTOR) begin mul_a[7:0]=read_data[head_index[1:0]]; mul_b[7:0]=reciprocal_q; end
        if(state==FACTOR || state==RUN) begin
            int request_power,request_group;
            request_power=int'(power_q); request_group=0;
            if(state==RUN) begin
                request_group=int'(group_q)+1;
                if(group_q==3) begin request_group=0; request_power=int'(power_q)-1; end
                for(int lane=0;lane<4;lane++) begin
                    int i;
                    i=int'(degree_q)-1-4*int'(group_q)-lane;
                    if(group_q==3 && lane==3) begin
                        mul_a[8*lane +:8]=power_q!=0 ? next_lead_q : 8'd0;
                        mul_b[8*lane +:8]=reciprocal_q;
                    end else begin
                        mul_a[8*lane +:8]=factor_q; mul_b[8*lane +:8]=i>=0 ? e_cache[i] : 8'd0;
                    end
                end
            end
            if(request_power>=0) begin
                for(int lane=0;lane<4;lane++) begin
                    int i,index;
                    i=int'(degree_q)-1-4*request_group-lane; index=request_power+i;
                    if(i>=0 && !(request_group==3 && lane==3)) begin
                        read_enable[index%4]=1; read_address[index%4]=3'(index/4);
                    end
                end
                if(degree_q==0 && request_group==0 && request_power>0) begin
                    read_enable[(request_power-1)%4]=1; read_address[(request_power-1)%4]=3'((request_power-1)/4);
                end
            end
        end
        if(state==REM_READ || (state==REM_CHECK && group_q!=3)) begin
            read_enable=15;
            for(int bank=0;bank<4;bank++) read_address[bank]=state==REM_READ ? 3'd0 : {1'b0,group_q}+3'd1;
        end
        if(state==OUT_HORNER) for(int lane=0;lane<4;lane++) begin
            mul_a[8*lane +:8]=acc_q[lane]; mul_b[8*lane +:8]=metadata[4*int'(out_group_q)+lane][15:8];
        end
        if(state==OUT_SCALE) for(int lane=0;lane<4;lane++) begin
            mul_a[8*lane +:8]=acc_q[lane]; mul_b[8*lane +:8]=metadata[4*int'(out_group_q)+lane][7:0];
        end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin state<=IDLE; done<=0; write_enable_q<=0; end
        else begin
            done<=0; write_enable_q<=0;
            case(state)
                IDLE: if(start) begin
                    degree_q<=0; e_nonzero_q<=0; numerator_degree_q<=-1; bad_q<=0; message_q<=0; state<=LOAD;
                end
                LOAD: if(accept_load) begin
                    if(load_address<8) for(int lane=0;lane<4;lane++)
                        if(load_data[8*lane +:8]!=0) numerator_degree_q<=7'(4*int'(load_address)+lane);
                    if(load_address>=12) for(int lane=0;lane<4;lane++) begin
                        e_cache[4*int'(load_address[1:0])+lane]<=load_data[8*lane +:8];
                        if(load_data[8*lane +:8]!=0) begin degree_q<=4'(4*int'(load_address[1:0])+lane); e_nonzero_q<=1; end
                    end
                    if(load_address==15) state<=SETUP;
                end
                SETUP: begin
                    bad_q<=!e_nonzero_q || numerator_degree_q>$signed({3'b000,degree_q}+7'd15);
                    reciprocal_q<=inverse_value; power_q<=15; group_q<=0; state<=HEAD;
                end
                HEAD: state<=FACTOR;
                FACTOR: begin factor_q<=mul_product[7:0]; f_cache[15]<=mul_product[7:0]; state<=RUN; end
                RUN: begin
                    if(degree_q==0 && group_q==0 && power_q>0) next_lead_q<=read_data[(int'(power_q)-1)%4];
                    for(int lane=0;lane<4;lane++) begin
                        int i,index;
                        logic [7:0] value;
                        i=int'(degree_q)-1-4*int'(group_q)-lane; index=int'(power_q)+i;
                        value=i>=0 ? read_data[index%4]^mul_product[8*lane +:8] : 8'd0;
                        if(group_q==3 && lane==3) begin
                            write_enable_q[head_index[1:0]]<=1; write_address_q[head_index[1:0]]<=head_index[4:2];
                            write_data_q[head_index[1:0]]<=0;
                            if(power_q!=0) begin factor_q<=mul_product[31:24]; f_cache[power_q-1'b1]<=mul_product[31:24]; end
                        end else if(i>=0) begin
                            write_enable_q[index%4]<=1; write_address_q[index%4]<=3'(index/4); write_data_q[index%4]<=value;
                            if(group_q==0 && lane==0) next_lead_q<=value;
                        end
                    end
                    if(group_q==3) begin
                        group_q<=0;
                        if(power_q==0) state<=DRAIN; else power_q<=power_q-1'b1;
                    end else group_q<=group_q+1'b1;
                end
                DRAIN: begin group_q<=0; state<=REM_READ; end
                REM_READ: state<=REM_CHECK;
                REM_CHECK: begin
                    for(int bank=0;bank<4;bank++)
                        if(4*int'(group_q)+bank<int'(degree_q) && read_data[bank]!=0) bad_q<=1;
                    if(group_q==3) begin out_group_q<=0; state<=OUT_INIT; end
                    else group_q<=group_q+1'b1;
                end
                OUT_INIT: begin
                    for(int lane=0;lane<4;lane++) acc_q[lane]<=f_cache[15];
                    horner_q<=14; state<=OUT_HORNER;
                end
                OUT_HORNER: begin
                    for(int lane=0;lane<4;lane++) acc_q[lane]<=mul_product[8*lane +:8]^f_cache[horner_q];
                    if(horner_q==0) state<=OUT_SCALE; else horner_q<=horner_q-1'b1;
                end
                OUT_SCALE: begin
                    for(int lane=0;lane<4;lane++) message_q[8*(4*int'(out_group_q)+lane) +:8]<=bad_q ? 8'd0 : mul_product[8*lane +:8];
                    if(out_group_q==3) state<=OUTPUT_WORD;
                    else begin out_group_q<=out_group_q+1'b1; state<=OUT_INIT; end
                end
                OUTPUT_WORD: if(out_ready) begin done<=1; state<=IDLE; end
                default: state<=IDLE;
            endcase
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n) begin
        if(accept_load) assert(!write_enable_q) else $fatal(1,"Gao recovery load/write ownership");
        if(state==RUN) assert(!$isunknown(mul_product)) else $fatal(1,"Gao recovery arithmetic X");
    end
`endif
endmodule
