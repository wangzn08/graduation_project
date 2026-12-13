// hqc_mul_phase4.sv
// 作用：缓存四相位稠密操作数，八路并行处理连续字，生成线性乘积后按 x^17669=1 折回。
// 迭代：独立架构实验，外部操作数由现有 KEM 的八个存储体按行提供。
module hqc_sparse_mul_b128_l8 #(parameter N=17669,B=128,WORDS=139,LOGN=15,MAX_W=76,BANKS=8,
    READ_AHEAD=2, RESIDENT_PRODUCT=1, STREAM_RESULT_PORT=1, WINDOW_MODE=1)(
    input wire clk,rst_n,start, input wire [6:0] weight,
    output wire idx_re, output wire [3:0] idx_group, input wire [119:0] idx_rdata,
    input wire [7:0] idx_rvalid, output wire [7:0] src_re, output wire [47:0] src_row,
    input wire [1023:0] src_rdata, input wire [7:0] src_rvalid,
    output reg result_we, output reg [7:0] result_waddr, output reg [127:0] result_wdata,
    output wire result_preview_valid, output wire [7:0] result_preview_addr,
    input wire stream_result,product_re,product_we, input wire [7:0] product_raddr,product_waddr,
    input wire [127:0] product_wdata, output wire product_rvalid, output wire [127:0] product_rdata,
    output wire busy,done
);
    localparam IDLE=0, LOAD=1, CLEAR=2, REQUEST=3, WAIT_IDX=4, SCAN=5,
               DRAIN=6, ADVANCE=7, FOLD=8, FLUSH=9, FINISH=10;
    reg [3:0] state;
    reg [5:0] read_row,load_row,clear_row;
    reg [6:0] term, count;
    reg [119:0] group_indices;
    wire [14:0] index=group_indices[(7-term[2:0])*15+:15];
    wire [7:0] base=index[14:7];
    wire [6:0] coarse={index[6:2],2'b00};
    assign busy=state!=IDLE && state!=FINISH;
    assign done=state==FINISH;
    assign idx_re=state==REQUEST;
    assign idx_group=term[6:3];
    wire load_issue=state==LOAD && read_row<18;
    // Only words 0..138 exist; banks 3..7 have no row 17.
    assign src_re=load_issue ? (read_row==17 ? 8'h07 : 8'hff) : 0;
    assign src_row={8{read_row}};
    wire load_write=state==LOAD && src_rvalid[0];
    reg [2:0] load_carry;
    reg scan_valid;
    reg [4:0] scan_row;
    wire [127:0] phase_word[8], contribution[8], clean[8];
    reg [127:0] previous_last;
    reg [7:0] fold_addr,fold_addr_q;
    wire [8:0] fold_third={1'b0,fold_addr}+9'd139;
    // Absolute accumulator addresses reach 281, so use nine bits.
    wire [8:0] first_update={1'b0,base}+{1'b0,scan_row,3'b0};
    wire [8:0] fold_high={1'b0,fold_addr}+9'd138;
    wire [127:0] acc_read[8];
    for(genvar b=0;b<8;b++) begin : g_lane
        wire [127:0] raw=src_rdata[(7-b)*128+:128];
        assign clean[b]=load_row!=17 ? raw :
                           b<2 ? raw : b==2 ? raw & 128'h1f : 128'b0;
        wire [2:0] carry;
        if(b==0) assign carry=load_row==0 ? 0 : load_carry;
        else assign carry=clean[b-1][127:125];
        prealign_bank #(.PACKED(1)) cache(clk,load_write,{1'b0,load_row},
                    {1'b0,read_row},clean[b],carry,index[1:0],phase_word[b]);
        wire [127:0] low;
        if(b==0) assign low=scan_row==0 ? 0 : previous_last;
        else assign low=phase_word[b-1];
        wire [255:0] moved={phase_word[b],low} << coarse;
        assign contribution[b]=moved[255:128];

        wire [2:0] lane=b-base[2:0];
        wire [8:0] update_addr=first_update+lane;
        wire [5:0] lookup_row=(state!=FOLD) ? update_addr[8:3] :
            b==fold_high[2:0] ? fold_high[8:3] :
            b==fold_third[2:0] ? fold_third[8:3] : {1'b0,fold_addr[7:3]};
        (* ram_style="block" *) reg [127:0] acc[0:35];
        reg [127:0] old_word,addend;
        reg [5:0] write_row;
        reg write_valid;
        always @(posedge clk) begin
            old_word<=acc[lookup_row];
            write_valid<=rst_n && scan_valid;
            if(scan_valid) begin
                write_row<=update_addr[8:3];
                addend<=contribution[lane];
            end
            if(state==CLEAR) acc[clear_row]<=0;
            else if(write_valid) acc[write_row]<=old_word^addend;
        end
        assign acc_read[b]=old_word;
    end
    assign result_preview_valid=state==FOLD;
    assign result_preview_addr=fold_addr;
    reg [3:0] fold_valid;
    reg [7:0] addr_pipe[4];
    reg [127:0] data_pipe[1:3];
    wire [2:0] lo_bank=fold_addr_q[2:0], hi_bank=lo_bank+3'd2, next_bank=lo_bank+3'd3;
    wire [127:0] folded=acc_read[lo_bank]^(acc_read[hi_bank]>>5)^(acc_read[next_bank]<<123);
    (* ram_style="block" *) reg [127:0] result_mem[0:138];
    reg [127:0] user_data;
    reg user_valid;
    assign product_rvalid=user_valid || (stream_result && fold_valid[3]);
    assign product_rdata=stream_result && fold_valid[3] ? data_pipe[3] : user_data;
    always @(posedge clk) begin
        user_data<=result_mem[product_raddr];
        if(product_we) result_mem[product_waddr]<=product_wdata;
        else if(fold_valid[3]) result_mem[addr_pipe[3]]<=data_pipe[3];
        user_valid<=rst_n && product_re;
        fold_valid<=rst_n ? {fold_valid[2:0],result_preview_valid} : 0;
        result_we<=rst_n && fold_valid[3];
        fold_addr_q<=fold_addr;
        addr_pipe[0]<=fold_addr;
        for(int d=1;d<4;d++) addr_pipe[d]<=addr_pipe[d-1];
        data_pipe[1]<=fold_addr_q==138 ? folded & 128'h1f : folded;
        data_pipe[2]<=data_pipe[1]; data_pipe[3]<=data_pipe[2];
        result_waddr<=addr_pipe[3]; result_wdata<=data_pipe[3];
        scan_valid<=rst_n && state==SCAN;
        scan_row<=read_row[4:0];
        if(scan_valid) previous_last<=phase_word[7];
        if(load_write) load_carry<=clean[7][127:125];
        if(!rst_n) state<=IDLE;
        else case(state)
            IDLE: if(start) begin count<=weight; term<=0; read_row<=0; load_row<=0; state<=LOAD; end
            LOAD: begin
                if(load_issue) read_row<=read_row+1'b1;
                if(load_write) begin
                    load_row<=load_row+1'b1;
                    if(load_row==17) begin clear_row<=0; state<=CLEAR; end
                end
            end
            CLEAR: if(clear_row==35) begin fold_addr<=0; state<=count==0 ? FOLD : REQUEST; end
                   else clear_row<=clear_row+1'b1;
            REQUEST: state<=WAIT_IDX;
            WAIT_IDX: if(&idx_rvalid) begin group_indices<=idx_rdata; read_row<=0; state<=SCAN; end
            SCAN: if(read_row==17) state<=DRAIN; else read_row<=read_row+1'b1;
            DRAIN: state<=ADVANCE;
            ADVANCE: begin
                read_row<=0;
                term<=term+1'b1;
                if(term+1'b1==count) begin fold_addr<=0;state<=FOLD;end
                else state<=term[2:0]==7 ? REQUEST : SCAN;
            end
            FOLD: if(fold_addr==138) state<=FLUSH; else fold_addr<=fold_addr+1'b1;
            FLUSH: if(result_we && result_waddr==138) state<=FINISH;
            FINISH: state<=IDLE;
            default: state<=IDLE;
        endcase
    end
endmodule
