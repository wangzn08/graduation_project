// 第十五轮：逐行双发，复用一套输入、前缀与打包控制。
// 迭代 9：封装的第二个环乘保留第一个环乘已装载的全部 r2 位置。
// 作用：统一环乘接口，顺序接收 128 位稠密输入，输出自然顺序的 128 位字。
// 第十五轮：八个 128 位库一拍形成一窗，行长七个完整字。
module hqc_map_keep #(parameter integer PAIRED=1)(
    input wire clk,rst_n,start,keep, input wire [1:0] mode, input wire [7:0] weight,
    input wire put, output wire put_ready, input wire [7:0] slot, input wire [15:0] position,
    input wire in_valid, input wire [127:0] in_word, output wire in_ready,
    output reg out_valid, output reg [8:0] out_addr, output reg [127:0] out_word,
    output wire busy, output reg done
);
    localparam IDLE=0, IN=1, EXTEND=2, BEGIN_DOT=3, RUN=4, WAIT_POS=5;
    // 迭代 4：启动后两个独立输入口，任一口可停顿。slot 是有效输入项的顺序编号。
    reg [7:0] pos_left;
    wire pos_fire=put && put_ready;
    wire final_position=pos_fire && pos_left==1;
    assign put_ready=pos_left!=0;
    always @(posedge clk) begin
        if(!rst_n) pos_left<=0;
        else if(start && !busy) pos_left<=keep ? 0 : weight;
        else if(pos_fire) pos_left<=pos_left-1'b1;
    end

    reg [2:0] state;
    wire [1:0] level=mode;
    reg [1:0] sel;
    reg [7:0] w; reg empty;
    reg [8:0] count,penultimate;
    reg last_in,last_out;
    reg [5:0] group;
    reg [2:0] part;
    reg [7:0] step;
    reg late,launch;
    // 最后位置于 P+1 写入寄存写口，最早在 P+2 访问。
    // D+5 启动后首个读窗行选择发生在 D+9，恰好接在 D+8 的最后装载之后。
    always @(posedge clk) begin
        if(!rst_n || start) begin step<=0; late<=0; end
        else begin
            step<={step[6:0],in_ready && last_in && in_valid};
            if(step[2]) late<=1;
        end
        launch<=rst_n && ((step[3] && !put_ready) || (final_position && late));
    end
    assign busy=state!=IDLE;
    assign in_ready=state==IN;
    wire load=(in_ready && in_valid) || state==EXTEND;
    (* ram_style="distributed" *) reg [127:0] prefix[0:7];
    reg [127:0] head;
    (* max_fanout=24 *) reg [2:0] next_k;
    // 倒数第二字读取 prefix[0] 并将地址置 1。末字将 prefix[1] 送入 head。
    // 延拓阶段每次读取下一字。load 为零时同时保持地址和已取出的字。
    always @(posedge clk) begin
        if(!rst_n || start) next_k<=0;
        else if(load && (state==EXTEND || last_in || count==penultimate)) next_k<=next_k+1'b1;
        if(load) head<=prefix[next_k];
    end
    reg [36:0] prev;
    wire [36:0] seam=state==IN ? in_word[36:0] : prev;
    wire [127:0] joined=sel==0 ? {head[122:0],seam[4:0]} :
                          sel==1 ? {head[116:0],seam[10:0]} : {head[90:0],seam};
    wire [127:0] data=state==EXTEND || last_in ? joined : in_word;
    wire [36:0] rest=sel==0 ? {32'b0,head[127:123]} :
                        sel==1 ? {26'b0,head[127:117]} : head[127:91];
    reg [2:0] part_q;
    reg load_q;
    reg [127:0] word_q;
    // 写前缀的三个低地址位和写使能同延一拍。首八次输入都在原始数据区。
    (* max_fanout=16 *) reg prefix_we;
    reg [2:0] prefix_pa;
    always @(posedge clk) begin
        prefix_we<=rst_n && in_ready && in_valid && count<8;
        prefix_pa<=count[2:0];
        if(prefix_we) prefix[prefix_pa]<=word_q;
    end
    wire issue,valid;
    wire [1023:0] tile;
    hqc_ring_core #(.PAIRED(PAIRED)) dot(
        .clk(clk),.rst_n(rst_n),.start(launch),.mode(sel),.weight(w),
        .put(pos_fire),.slot(slot),.position(position),.load(load_q),
        .preview(load),.group(group),.part(part_q),.word_in(word_q),.tile(tile),.valid(valid),.issue(issue));
    reg [8:0] dst;
    reg [3:0] slice; reg [1:0] carry;
    // 预选计数器直接控制八选一。空闲时停在 0，连续出块时末拍同时预取下一块。
    (* max_fanout=24 *) reg [2:0] pick;
    reg [127:0] selected;
    always @(posedge clk) begin
        if(!rst_n || start) pick<=0;
        else if(valid || pick!=0) pick<=pick+1'b1;
        selected<=tile[128*pick+:128];
    end
    wire [127:0] packed_data=selected;
    wire writing=slice<7;
    wire zero=state==RUN && empty;
    wire emit=zero || writing;
    wire finish=state==RUN && emit && last_out;

    always @(posedge clk) begin
        if(!rst_n) state<=IDLE;
        else case(state)
            IDLE: if(start) begin
                w<=weight; empty<=weight==0; sel<=level; count<=0; group<=0; part<=0;
                penultimate<=level==0 ? 137 : level==1 ? 279 : 449;
                last_in<=0;
                state<=IN;
            end
            IN: if(in_valid) begin
                count<=count+1'b1;
                last_in<=count==penultimate;
                if(last_in) state<=EXTEND;
            end
            EXTEND: if(step[7]) state<=(!put_ready || final_position) ? BEGIN_DOT : WAIT_POS;
            WAIT_POS: if(final_position) state<=BEGIN_DOT;
            BEGIN_DOT: state<=RUN;
            RUN: if(finish) state<=IDLE;
            default: state<=IDLE;
        endcase
        if(load) begin
            if(part==7) begin group<=group+1'b1; part<=0; end
            else part<=part+1'b1;
            prev<=rest;
        end
        load_q<=rst_n && load; word_q<=data; part_q<=part;
        if(!rst_n || state!=RUN || finish) begin
            dst<=0; last_out<=0; slice<=8; carry<=0;
        end else begin
            if(valid) begin slice<=0; end
            else if(writing) begin
                slice<=slice+1'b1;
            end
            if(slice==7) carry<=carry-1'b1;
            if(emit) begin
                dst<=dst+1'b1;
                last_out<=dst==penultimate;
            end
        end
        out_valid<=rst_n && state==RUN && emit;
        done<=rst_n && finish;
        out_addr<=dst;
        out_word[4:0]<=zero ? 0 : packed_data[4:0];
        out_word[10:5]<=zero || (last_out && sel==0) ? 0 : packed_data[10:5];
        out_word[36:11]<=zero || (last_out && sel!=2) ? 0 : packed_data[36:11];
        out_word[127:37]<=zero || last_out ? 0 : packed_data[127:37];
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n) begin
        if(start && (busy || mode==3 ||
               weight>(level==0 ? 76 : level==1 ? 114 : 150))) $fatal(1,"invalid request");
        if(pos_fire && (slot!=w-pos_left || position>=(sel==0 ? 17669 : sel==1 ? 35851 : 57637)))
            $fatal(1,"support order or range");

        if(valid && writing && slice!=7) $fatal(1,"serializer overrun");
        if(in_ready && last_in && (next_k!==1 || head!==prefix[0]))
            $fatal(1,"prefix changed while waiting for final word");
        if(state==EXTEND && (!step || (step & (step-1))!=0 ||
            head!==prefix[(next_k-1)&7])) $fatal(1,"extension address");
    end
    // synthesis translate_on
endmodule
