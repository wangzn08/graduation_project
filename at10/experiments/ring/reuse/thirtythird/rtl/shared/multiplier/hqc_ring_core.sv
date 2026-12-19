// 第十五轮：按奇偶槽拆分支撑，两路每拍各算一项，同一个寄存器累加当前行。
module hqc_ring_core #(parameter integer PAIRED=1)(
    input wire clk, rst_n, start, input wire [1:0] mode, input wire [7:0] weight,
    input wire put, input wire [7:0] slot, input wire [15:0] position,
    input wire load,preview, input wire [5:0] group, input wire [2:0] part, input wire [127:0] word_in,
    output reg valid, output reg [1023:0] tile, output wire issue
);
    reg [15:0] n,base;
    wire [7:0] steps=weight[7:1]+weight[0];
    reg odd;
    reg [7:0] w,tap,stop;
    reg [6:0] remaining;
    reg [2:0] gap;
    // 提前一拍比较。单项时每次重新开始也要置位。
    reg final_tap,only;
    assign issue=remaining!=0 && gap==0;
    always @(posedge clk) begin
        if(!rst_n || start) begin
            n<=mode==0 ? 17669 : mode==1 ? 35851 : 57637;
            w<=steps; stop<=steps-2'd2; only<=steps==1; final_tap<=steps==1; odd<=weight[0];
            remaining<=!rst_n || weight==0 ? 0 : mode==0 ? 20 : mode==1 ? 41 : 65;
            tap<=0; base<=0; gap<=0;
        end else if(gap!=0) gap<=gap-1'b1;
        else if(issue) begin
            final_tap<=final_tap ? only : tap==stop;
            if(final_tap) begin
                remaining<=remaining-1'b1;
                base<=base+896;
                tap<=0;
                if(w<8) gap<=8-w;
            end else tap<=tap+1'b1;
        end
    end

    wire [1023:0] even_data,odd_data;
    hqc_row_read #(.SIDE(0),.PAIRED(PAIRED)) even(.pad(1'b0),.aligned(even_data),.*);
    hqc_row_read #(.SIDE(1),.PAIRED(PAIRED)) other(.pad(odd && final_tap),.aligned(odd_data),.*);
    reg [895:0] acc;
    wire [895:0] sum=acc^even_data[895:0]^odd_data[895:0];
    reg [11:0] live;
    reg [10:0] last;
    (* max_fanout=48 *) reg retire,clear_acc;
    // 复位后第一拍清空累加器。有效链在复位沿已清空，下一次发射要等重新装载。
    always @(posedge clk) clear_acc<=!rst_n || (!start && live[10] && last[10]);
    always @(posedge clk) retire<=rst_n && !start && live[10] && last[10];
    always @(posedge clk) begin
        live<=!rst_n || start ? 0 : {live[10:0],issue};
        last<={last[9:0],final_tap};
        valid<=rst_n && retire;
        if(clear_acc) acc<=0;
        else if(live[11]) acc<=sum;
        if(retire) tile<={128'b0,sum};
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n) begin
        if(put && slot>=150) $fatal(1,"support address");
        if(issue && put) $fatal(1,"support collision");
        if(live[2] && preview) $fatal(1,"shared address collision");
        if(live[11] && ^sum===1'bx) $fatal(1,"unknown row");
    end
    // synthesis translate_on
endmodule

// 两个读窗分别持有一份稠密多项式，广播写，按位置独立寻址。无内部倍频。
module hqc_row_read #(parameter integer SIDE=0, PAIRED=1)(
    input wire clk,rst_n,put,load,preview,pad,input wire [5:0] group,input wire [2:0] part,
    input wire [7:0] slot,tap,input wire [15:0] position,base,n,input wire [127:0] word_in,
    output reg [1023:0] aligned
);
    // 1024 对应十位行内地址。单次减法和条件加法完成环位置归一化。
    (* ram_style="distributed" *) reg [15:0] support[0:74];
    reg [15:0] exp,origin;
    reg write_pos;
    reg [7:0] write_slot;
    reg [15:0] write_data;
    (* max_fanout=12 *) reg [15:0] pos;
    reg [16:0] delta;
    reg [1:0] displacement1,displacement2,displacement3;
    (* max_fanout=24 *) reg [5:0] row,row1;
    (* max_fanout=24 *) reg [9:0] shift0,shift1,shift2;
    always @(posedge clk) begin
        write_pos<=rst_n && put && slot[0]==SIDE;
        write_slot<={1'b0,slot[7:1]};
        write_data<=position;
        if(write_pos) support[write_slot]<=write_data;
        exp<=pad ? 0 : support[tap]; origin<=base;
        delta<={1'b0,origin}-{1'b0,exp};
        pos<=delta[16] ? delta[15:0]+n : delta[15:0];
        // 每个 128 位 bank 读本行或下一行，前 896 位恒为有效。
        displacement1<=origin[6:5];
        displacement2<=displacement1;
        displacement3<=displacement2;
        row<=preview ? group : pos[15:10];
        row1<=pos[15:10]+1'b1;
        shift0<=pos[9:0];
        shift1<=shift0;
        shift2<=shift1;
    end
    wire [1023:0] banks;
    reg [127:0] din;
    reg [7:0] we;
    always @(posedge clk) begin
        din<=word_in;
        we<=rst_n && load ? 8'b1<<part : 0;
    end
    genvar j,k;
    generate for(j=0;j<8;j=j+1) begin: stripe
        (* ram_style="distributed" *) reg [127:0] mem[0:63];
        reg [5:0] addr;
        reg [127:0] data;
        // 装载时强制比较结果为零，行选择与计算共用，两位地址共享同一个选择信号。
        reg next_row;
        always @(posedge clk) next_row<=preview ? 1'b0 : pos[9:7]>j;
        wire [5:0] chosen;
        for(k=0;k<6;k=k+2) begin: address_bits
            LUT6_2 #(.INIT(64'hfff00f00cacacaca)) select_row(
                .I0(row[k]),.I1(row1[k]),.I2(next_row),.I3(row[k+1]),.I4(row1[k+1]),
                .I5(1'b1),.O5(chosen[k]),.O6(chosen[k+1]));
        end
        always @(posedge clk) begin
            addr<=chosen;
            if(we[j]) mem[addr]<=din;
            data<=mem[addr];
        end
        assign banks[j*128+:128]=data;
    end endgenerate


    // 第十五轮：先整窗右移 0..3 位，再在 256 个四位单元内做四进制循环移位。
    // 低位已决定高位的进位。每层四组选通，两个目的位置共用一个 LUT6_2。
    function automatic [3:0] two_of_four(input [1:0] s);
        case(s)
            0: two_of_four=4'b0011;
            1: two_of_four=4'b0110;
            2: two_of_four=4'b1100;
            3: two_of_four=4'b1001;
        endcase
    endfunction
    wire [1023:0] plane[0:4];
    (* max_fanout=24 *) reg [1023:0] fine;
    always @(posedge clk) fine<={banks,banks}>>shift2[1:0];
    assign plane[0]=fine;
    genvar d,h,r,q;
    generate for(d=0;d<4;d=d+1) begin: digit
        localparam integer S=1<<(2*d);
        for(h=0;h<S;h=h+1) begin: low
            reg [1:0] turns;
            (* max_fanout=24 *) reg [3:0] pick[0:d];
            (* max_fanout=24 *) reg [d+1:0] odd;
            integer a;
            // 低 d 个四进制位被对齐到 h。高位需要额外加一次相应的进位。
            if(d==0) always @(posedge clk) turns<=shift1[3:2];
            else always @(posedge clk) turns<=shift1[2*d+2+:2]+(shift1[2*d+1:2]>S-1-h);
            always @(posedge clk) begin
                pick[0]<=two_of_four(turns);odd[0]<=turns[0];
                for(a=1;a<=d;a=a+1) pick[a]<=pick[a-1];
                odd[d+1:1]<=odd[d:0];
            end
            for(r=0;r<64/S;r=r+1) begin: high
                localparam integer P=4*(r*4*S+h);
                for(q=0;q<4;q=q+1) begin: bit_lane
                    reg [3:0] u,v;
                    integer digit_in;
                    always @(posedge clk) begin
                        for(digit_in=0;digit_in<4;digit_in=digit_in+1) begin
                            u[digit_in]<=pick[d][(digit_in+2)%4] ? 0 : plane[d][P+q+4*S*digit_in];
                            v[digit_in]<=pick[d][digit_in] ? 0 : plane[d][P+q+4*S*digit_in];
                        end
                    end
                    LUT6_2 #(.INIT(64'hFAFAFFCCFFCCFAFA)) lo(
                        .I0(u[0]),.I1(u[1]),.I2(u[2]),.I3(u[3]),.I4(odd[d+1]),.I5(1'b1),
                        .O5(plane[d+1][P+q]),.O6(plane[d+1][P+q+4*S]));
                    LUT6_2 #(.INIT(64'hFAFAFFCCFFCCFAFA)) hi(
                        .I0(v[0]),.I1(v[1]),.I2(v[2]),.I3(v[3]),.I4(odd[d+1]),.I5(1'b1),
                        .O5(plane[d+1][P+q+8*S]),.O6(plane[d+1][P+q+12*S]));
                end
            end
        end
    end endgenerate
    reg [10:0] empty;
    always @(posedge clk) begin
        empty<={empty[9:0],pad};
        if(empty[10]) aligned<=0;
        else aligned<=plane[4];
    end
endmodule
