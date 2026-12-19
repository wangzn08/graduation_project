// 第三十七轮 row。每行输出七个整字，保留 15 位细移余量。八库读窗直接切地址，省下的一拍用于第三级四进制粗移。
// 仍先配对并校正两路差值，再异或并共享精移位。仅用于 16 位分组。
module hqc_six_select(
    input wire clk,rst,valid,
    input wire [15:0] origin,pos_a,pos_b,length,
    input wire active_a,active_b,
    input wire [1023:0] data_a,data_b,
    output wire [19:0] addr_a,addr_b,
    output wire [895:0] aligned
);
    localparam integer LOW=4, U=6, V=5, WINDOW=911, LAST=9;
    wire [15:0] pos[0:1];
    assign pos[0]=pos_a;
    assign pos[1]=pos_b;
    wire [19:0] address[0:1];
    assign addr_a=address[0];
    assign addr_b=address[1];
    wire [1023:0] shifted[0:1];
    reg [15:0] origin_q;
    reg [15:0] norm[0:1],physical[0:1];
    reg [LOW-1:0] delta;
    reg [4:0] va,vb;
    // 第 0 拍提供行首和索引，位置表在此沿后给出位置与有效位。
    always @(posedge clk)begin
        origin_q<=origin;
        va<={va[3:0],active_a};
        vb<={vb[3:0],active_b};
        delta<=vb[2] ? norm[1][LOW-1:0]-norm[0][LOW-1:0] : 0;
    end
    wire use_a=delta[3];
    wire use_b=delta[0];
    // 第 5 拍开始，直到两路最后一级粗移数据有效。
    (* shreg_extract="no",max_fanout=32 *) reg [1:0] fix[5:LAST];
    (* shreg_extract="no",max_fanout=32 *) reg [LOW-1:0] fine[5:11];
    always @(posedge clk)begin
        fix[5]<={use_b,use_a};
        fine[5]<=physical[0][LOW-1:0]-(use_a ? LOW'(U) : LOW'(0));
        for(integer k=6;k<=LAST;k=k+1)fix[k]<=fix[k-1];
        for(integer k=6;k<=11;k=k+1)fine[k]<=fine[k-1];
    end
    for(genvar g=0;g<2;g=g+1)begin: reader
        localparam integer ID=g;
        localparam integer AMT=(ID==0) ? U:V;
        reg [16:0] raw,diff;
        reg [15:0] wrap;
        reg [5:0] current,next_page,turn;
        reg [7:0] pick;
        wire borrow=(ID==0 ? use_a : use_b) && physical[ID][3:0]<AMT;
        always @(posedge clk)begin
            raw<={1'b0,origin_q}-{1'b0,pos[ID]};
            diff<=raw;
            wrap<=raw[15:0]+length;
            norm[ID]<=diff[16] ? wrap : diff[15:0];
            physical[ID]<=norm[ID];
            // 直接切片，提前一拍给出两个页号及 16 位组内转量。负借位模 64。
            current<=physical[ID][15:10];
            next_page<=physical[ID][15:10]+1'b1;
            turn<=physical[ID][9:4]-borrow;
            for(integer col=0;col<8;col=col+1)pick[col]<=physical[ID][9:7]>col;
        end
        assign address[ID]={current,next_page,pick};
        hqc_six_coarse path(.clk(clk),.enable(ID==0 ? va[4]:vb[4]),.turn(turn),
                           .banks(ID==0 ? data_a:data_b),.shifted(shifted[ID]));
    end
    // 第 10 拍锁存合并值。局部位移后的选项共四位，选择信号共两位。
    reg [WINDOW-1:0] merged;
    for(genvar j=0;j<WINDOW;j=j+1)begin: combine
        wire a=fix[LAST][0] ? shifted[0][j+U]:shifted[0][j];
        wire b=fix[LAST][1] ? shifted[1][j+V]:shifted[1][j];
        always @(posedge clk)merged[j]<=a^b;
    end
    if(1)begin: common4
        reg [907:0] partial;
        for(genvar i=0;i<908;i=i+1)begin: first
            wire [3:0] taps=merged[i+:4];
            always @(posedge clk)partial[i]<=taps[fine[10][1:0]];
        end
        for(genvar i=0;i<896;i=i+1)begin: second
            wire [3:0] taps={partial[i+12],partial[i+8],partial[i+4],partial[i]};
            assign aligned[i]=taps[fine[11][3:2]];
        end
    end
    // synthesis translate_off
    reg [4:0] running;
    always @(posedge clk)begin
        running<=rst ? 0:{running[3:0],valid};
        if(!rst && running[4])begin
            if(!(delta==0 || delta==5 || delta==10 || delta==15))$fatal(1,"illegal residual");
            if(vb[3] && !va[3])$fatal(1,"B-only slot");
            if(vb[3] && (((use_b ? V:0)-(use_a ? U:0))&((1<<LOW)-1))!=delta)$fatal(1,"bad relative shift");
        end
    end
    // synthesis translate_on
endmodule

// 64 个 16 位字。T 采样控制，T+1 采样 banks，T+3 沿后得到旋转后的自然位序。
module hqc_six_coarse(
    input wire clk,
    input wire enable,
    input wire [5:0] turn,
    input wire [1023:0] banks,
    output wire [1023:0] shifted
);
    function automatic [3:0] two_of_four(input [1:0] s);
        case (s)
            0: two_of_four=4'b0011;
            1: two_of_four=4'b0110;
            2: two_of_four=4'b1100;
            3: two_of_four=4'b1001;
        endcase
    endfunction

    wire [1023:0] src[0:2],dst[0:2];
    assign src[0]=banks;
    assign src[1]=dst[0];
    assign src[2]=dst[1];
    assign shifted=dst[2];
    // 高位数码需加上原输出字编号低位与转量低位相加的进位。
    for(genvar d=0;d<3;d=d+1)begin: digit
        localparam integer S=1<<(2*d);
        for(genvar h=0;h<S;h=h+1)begin: low
            wire [1:0] turns;
            if(d==0)begin: first
                assign turns=turn[1:0];
            end else if(d==1)begin: second
                reg [1:0] amount;
                always @(posedge clk)amount<=turn[3:2]+(turn[1:0]>3-h);
                assign turns=amount;
            end else begin: third
                reg [1:0] amount,amount_q;
                always @(posedge clk)begin
                    amount<=turn[5:4]+(turn[3:0]>15-h);
                    amount_q<=amount;
                end
                assign turns=amount_q;
            end
            (* max_fanout=24 *) reg [3:0] pick;
            (* max_fanout=24 *) reg odd_in,odd;
            always @(posedge clk)begin
                pick<=(d==0 && !enable) ? 4'hf : two_of_four(turns);
                odd_in<=turns[0];
                odd<=odd_in;
            end
            for(genvar r=0;r<16/S;r=r+1)begin: high
                localparam integer P=16*(4*S*r+h);
                for(genvar q=0;q<16;q=q+1)begin: bit_lane
                    reg [3:0] u,v;
                    integer k;
                    always @(posedge clk)begin
                        for(k=0;k<4;k=k+1)begin
                            u[k]<=pick[(k+2)%4] ? 1'b0 : src[d][P+q+16*S*k];
                            v[k]<=pick[k] ? 1'b0 : src[d][P+q+16*S*k];
                        end
                    end
                    LUT6_2 #(.INIT(64'hFAFAFFCCFFCCFAFA)) lo(
                        .I0(u[0]),.I1(u[1]),.I2(u[2]),.I3(u[3]),.I4(odd),.I5(1'b1),
                        .O5(dst[d][P+q]),.O6(dst[d][P+q+16*S]));
                    LUT6_2 #(.INIT(64'hFAFAFFCCFFCCFAFA)) hi(
                        .I0(v[0]),.I1(v[1]),.I2(v[2]),.I3(v[3]),.I4(odd),.I5(1'b1),
                        .O5(dst[d][P+q+32*S]),.O6(dst[d][P+q+48*S]));
                end
            end
        end
    end

endmodule
