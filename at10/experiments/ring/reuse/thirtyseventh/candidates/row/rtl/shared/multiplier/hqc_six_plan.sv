// 第三十四轮。三档六桶配对。HQC-3 中 n = -5 (mod 16)，同余项按位置降序。
// 每一对在所有行的相对转量均为 0、5、10 或 15。末项后第九拍计划有效。
module hqc_six_plan(
    input wire clk,rst,start,reverse_tie,pos_valid,
    input wire [7:0] weight,
    input wire [15:0] pos,input wire [6:0] index,
    output reg [15:0] a,b,output reg done,
    output reg b_valid,a_valid
);
    function automatic [3:0] code(input [15:0] p);
        code=4'd13*p[3:0];
    endfunction
    function automatic [2:0] first(input [5:0] bits);
        casez (bits)
            6'b?????1: first=0;
            6'b????10: first=1;
            6'b???100: first=2;
            6'b??1000: first=3;
            6'b?10000: first=4;
            default: first=5;
        endcase
    endfunction

    // 第 0 拍对输入译码。位置只在握手时计入，桶号、桶内余数均仅取决于低四位。
    reg [7:0] left;
    reg [8:0] tail;
    reg take;
    reg [15:0] p;
    reg [2:0] bucket;
    reg [1:0] offset;
    wire [3:0] j=code(pos);
    always @(posedge clk)begin
        if(rst || start)begin
            left<=rst ? 0 : weight;
            take<=0;
            tail<=0;
            done<=0;
        end else begin
            take<=pos_valid && left!=0;
            if(pos_valid && left!=0)left<=left-1'b1;
            tail<={tail[7:0],pos_valid && left==1};
            if(tail[8])done<=1;
        end
        p<=pos;
        bucket<=j/3;
        offset<=j%3;
    end

    // 第 1 拍更新桶并取写入前的旧位置，连续命中同桶时也维持正确的奇偶性。
    (* ram_style="distributed" *) reg [15:0] saved[0:5];
    reg [1:0] residue[0:5];
    reg [5:0] occupied;
    wire [5:0] adjacent;
    for(genvar h=0;h<5;h=h+1)begin: edge_test
        assign adjacent[h]=residue[h+1]<residue[h];
    end
    assign adjacent[5]=residue[0]<2;
    // 第 2 拍。j=3*桶号+桶内余数，非回绕间距小于 3 当且仅当余数下降。
    // 六桶都落单时，按 0 到 5 顺序取首个合格间距，15 到 0 亦可。
    wire [2:0] from=first(adjacent);
    wire [2:0] to=from==5 ? 0 : from+1'b1;
    reg [2:0] prev_bucket,next_bucket;
    reg rescue;
    always @(posedge clk)begin
        prev_bucket<=from;
        next_bucket<=to;
        rescue<=&occupied;
    end
    wire extra=tail[2] && rescue;
    wire draining=|tail[6:2];
    wire [2:0] head=first(occupied);
    wire [2:0] src_a=extra ? next_bucket : head;
    wire [2:0] src_b=take ? bucket : prev_bucket;
    wire [5:0] drop=(6'b1<<prev_bucket)|(6'b1<<next_bucket);
    always @(posedge clk)begin
        if(take)begin
            saved[bucket]<=p;
            residue[bucket]<=offset;
        end
        if(rst || start)occupied<=0;
        else if(take)occupied<=occupied^(6'b1<<bucket);
        else if(extra)occupied<=occupied & ~drop;
        else if(draining)occupied<=occupied & (occupied-1'b1);
    end

    // 第 3 至 7 拍。先发可选补配，再按桶号发单项，余下位置补空。
    // 普通配对也走同样的流水，两次握手之间不要求空拍。
    reg [15:0] x,y,xq,yq;
    reg emit,sort_pair,use_a,use_b;
    reg emit_q,swap,live_a,live_b;
    wire paired=take && occupied[bucket];
    always @(posedge clk)begin
        x<=take ? p : saved[src_a];
        y<=saved[src_b];
        sort_pair<=take;
        use_a<=paired || (draining && |occupied);
        use_b<=paired || extra;
        xq<=x;
        yq<=y;
        // 同桶时 j 大者在 A。同余时选取只会令相对转量增加 5 的回绕方向。
        swap<=sort_pair && (code(x)<code(y) || (code(x)==code(y) && (reverse_tie ? x<y : x>y)));
        live_a<=use_a;
        live_b<=use_b;
        if(rst || start)begin
            emit<=0;
            emit_q<=0;
        end else begin
            emit<=paired || draining;
            emit_q<=emit;
        end
    end

    // 第 9 拍写入最后的槽。单项的 B 复制 A，空槽两路均为位置 0。
    // 计划每次从槽 0 覆盖，最后的写地址至多 79。读口延迟一个上升沿。
    (* ram_style="distributed" *) reg [33:0] slots[0:79];
    reg [6:0] wr;
    wire [15:0] out_a=live_a ? (swap ? yq : xq) : 16'b0;
    wire [15:0] out_b=live_b && !swap ? yq : (live_a ? xq : 16'b0);
    always @(posedge clk)begin
        if(rst || start)wr<=0;
        else if(emit_q)begin
            slots[wr]<={live_a,live_b,out_a,out_b};
            wr<=wr+1'b1;
        end
        {a_valid,b_valid,a,b}<=slots[index];
    end
endmodule
