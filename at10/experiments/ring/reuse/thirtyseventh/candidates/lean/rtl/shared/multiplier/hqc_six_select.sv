// 第 37 轮。单读对照的精简版。显式移除第二条粗移通路、相对修正和两路合并。
// 仍保留第 36 轮相同的 768 位分页、模 3 与模 16 转置和末端四位精移位。
module hqc_six_select(
    input wire clk,rst,valid,
    input wire [15:0] origin,pos_a,length,
    input wire [767:0] data_a,
    output wire [45:0] addr_a,
    output wire [741:0] aligned
);
    reg [15:0] origin_q,norm,physical,wrap;
    reg [16:0] raw,diff;
    reg [6:0] page,current,next_page;
    reg [9:0] phase;
    reg [31:0] pick;
    reg [5:0] turn;
    (* shreg_extract="no",max_fanout=32 *) reg [3:0] fine[5:11];
    always @(posedge clk)begin
        origin_q<=origin;
        raw<={1'b0,origin_q}-{1'b0,pos_a};
        diff<=raw;
        wrap<=raw[15:0]+length;
        norm<=diff[16] ? wrap : diff[15:0];
        physical<=norm;
        page<=physical[15:8]/8'd3;
        phase[9:8]<=physical[15:8]%8'd3;
        phase[7:0]<=physical[7:0];
        current<=page;
        next_page<=page+7'd1;
        turn<=phase[9:4];
        for(integer col=0;col<32;col=col+1)pick[col]<=phase[9:3]>=3*(col+1);
        fine[5]<=physical[3:0];
        for(integer k=6;k<=11;k=k+1)fine[k]<=fine[k-1];
    end
    assign addr_a={current,next_page,pick};
    wire [767:0] shifted;
    hqc_six_coarse path(.clk(clk),.enable(1'b1),.turn(turn),.banks(data_a),.shifted(shifted));
    reg [756:0] merged;
    always @(posedge clk) merged<=shifted[756:0];
    reg [753:0] partial;
    for(genvar i=0;i<754;i=i+1)begin: first
        wire [3:0] taps=merged[i+:4];
        always @(posedge clk)partial[i]<=taps[fine[10][1:0]];
    end
    for(genvar i=0;i<742;i=i+1)begin: second
        wire [3:0] taps={partial[i+12],partial[i+8],partial[i+4],partial[i]};
        assign aligned[i]=taps[fine[11][3:2]];
    end
endmodule

// 48 个 16 位字。T 采样控制，T+1 采样 banks，T+2 沿后输出循环右移结果。
module hqc_six_coarse(
    input wire clk,
    input wire enable,
    input wire [5:0] turn,
    input wire [767:0] banks,
    output wire [767:0] shifted
);
    function automatic [3:0] two_of_four(input [1:0] s);
        case (s)
            0: two_of_four=4'b0011;
            1: two_of_four=4'b0110;
            2: two_of_four=4'b1100;
            3: two_of_four=4'b1001;
        endcase
    endfunction

    // 字 i 的 CRT 地址为 (i mod 3, i mod 16)。转置、还原仅用静态连线。
    wire [767:0] src[0:1], dst[0:1];
    for(genvar i=0;i<48;i=i+1)begin: transpose
        localparam integer P=16*((i%3)*16+i%16);
        assign src[0][P+:16]=banks[16*i+:16];
        assign shifted[16*i+:16]=dst[1][P+:16];
    end

    // 两级分别覆盖列号的两个四进制位。第二级另加低位相加产生的进位。
    for(genvar d=0;d<2;d=d+1)begin: digit
        localparam integer S=1<<(2*d);
        for(genvar h=0;h<S;h=h+1)begin: low
            wire [1:0] turns;
            if(d==0)begin: first
                assign turns=turn[1:0];
            end else begin: addition
                reg [1:0] amount;
                always @(posedge clk) amount<=turn[3:2]+(turn[1:0]>3-h);
                assign turns=amount;
            end
            (* max_fanout=24 *) reg [3:0] pick;
            (* max_fanout=24 *) reg odd_in,odd;
            always @(posedge clk)begin
                pick<=two_of_four(turns);
                odd_in<=turns[0];
                odd<=odd_in;
            end
            for(genvar r=0;r<12/S;r=r+1)begin: high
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

    // T 按 turn 查模 3 余数，T+1 用保留码 3 关断整路，不增加逐位门电路。
    localparam [63:0] REM_LO=64'h2492492492492492;
    localparam [63:0] REM_HI=64'h4924924924924924;
    reg [1:0] rem_q;
    reg active;
    (* max_fanout=32 *) reg [1:0] shift;
    always @(posedge clk)begin
        rem_q<={REM_HI[turn],REM_LO[turn]};
        active<=enable;
        shift<=active ? rem_q : 2'd3;
    end
    for(genvar p=0;p<256;p=p+1)begin: exchange
        wire a=dst[0][p];
        wire b=dst[0][p+256];
        wire c=dst[0][p+512];
        LUT6_2 #(.INIT(64'h00AAF0CC00F0CCAA)) pair(
            .I0(a),.I1(b),.I2(c),.I3(shift[0]),.I4(shift[1]),.I5(1'b1),
            .O5(src[1][p]),.O6(src[1][p+256]));
        assign src[1][p+512]=shift==0 ? c : shift==1 ? a : shift==2 ? b : 1'b0;
    end
endmodule
