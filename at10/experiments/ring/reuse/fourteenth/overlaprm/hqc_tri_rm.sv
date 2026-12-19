// 作用：三档 RM 译码，128 位输入，16 字 FIFO，按符号输出译码字节。
// 第十四轮 OverlapRM：利用通道尾部延迟，将下一符号装载与本符号计算重叠。
// 第十四轮：16 路并行、三级反馈延迟，首级完成精确除二，按遍历次序保留同幅首峰。
module hqc_tri_bfly #(parameter W=3, STAGE=0) (
    input wire clk,reset,take,
    input wire [16*W-1:0] din,
    output reg [16*(W+1)-1:0] dout,
    output reg give
);
    localparam D=1<<STAGE;
    genvar j;
    generate if(STAGE<4) begin: parallel
        always @(posedge clk) give<=!reset && take;
        for(j=0;j<16;j=j+1) begin: pair
            wire signed [W:0] a=$signed(din[(j&~D)*W+:W]);
            wire signed [W:0] b=$signed(din[(j|D)*W+:W]);
            // 首级输入 h=(2*total-copies-1)/2。和需补一，差无需补偿。
            if(j&D) always @(posedge clk) dout[j*(W+1)+:W+1]<=a-b;
            else if(STAGE==0) always @(posedge clk) dout[j*(W+1)+:W+1]<=a+b+1'b1;
            else always @(posedge clk) dout[j*(W+1)+:W+1]<=a+b;
        end
    end else begin: temporal
        localparam LAT=D/16;
        reg [STAGE-4:0] cursor;
        reg warm;
        wire upper=cursor[STAGE-4];
        always @(posedge clk) begin
            give<=!reset && take && (warm || upper);
            if(reset) begin cursor<=0;warm<=0;end
            else if(take) begin cursor<=cursor+1'b1;warm<=warm || upper;end
        end
        for(j=0;j<16;j=j+1) begin: delay
            reg signed [W:0] fifo[0:LAT-1];
            wire signed [W:0] a=fifo[LAT-1];
            wire signed [W:0] b=$signed(din[j*W+:W]);
            integer k;
            always @(posedge clk) if(take) begin
                for(k=1;k<LAT;k=k+1) fifo[k]<=fifo[k-1];
                fifo[0]<=upper ? a-b : b;
                dout[j*(W+1)+:W+1]<=upper ? a+b : a;
            end
        end
    end endgenerate
endmodule

// 每个符号等待 3 或 5 个字全部入队。满载时，上一符号的最后 3 或 5 步与出队重叠。
// 无输入反压，允许的突发节奏由上游保证。仅在整帧末尾冲出 7 个向量。
module hqc_tri_rm(
    input wire clk,rst_n,start,
    input wire [1:0] mode,
    input wire take,
    input wire [127:0] data,
    output reg valid,output reg [7:0] symbol,output reg last
);
    wire reset=!rst_n || start;
    reg [2:0] copies,word_id;
    reg [6:0] todo,remain;
    reg [4:0] rd,wr;
    (* ram_style="distributed" *) reg [127:0] queue[0:15];
    wire [4:0] queued=wr-rd;
    reg [3:0] active;
    reg [2:0] flush;
    // active 在装载最后一个字后变为 8，倒数到 copies 时允许下一批开始出队。
    wire pop=todo!=0 && (word_id!=0 || (active<=copies && queued>=copies));
    wire advance=pop || active!=0;
    wire [2:0] lane_id=copies-1'b1-word_id;
    always @(posedge clk) begin
        if(reset) begin
            rd<=0;wr<=0;word_id<=0;active<=0;flush<=0;
            copies<=mode==0 ? 3 : 5;
            todo<=!rst_n ? 0 : mode==0 ? 46 : mode==1 ? 56 : 90;
        end else begin
            if(take) begin queue[wr[3:0]]<=data;wr<=wr+1'b1;end
            if(active!=0) begin
                active<=active-1'b1;
                if(active==1 && !todo) flush<=7;
            end else if(flush!=0) flush<=flush-1'b1;
            if(pop) begin
                rd<=rd+1'b1;
                if(word_id+1'b1==copies) begin
                    active<=8;word_id<=0;todo<=todo-1'b1;
                end else word_id<=word_id+1'b1;
            end
        end
    end
    // 第 k 个到达的字分配到 i=copies-1-k 路。输出低端多留 i 组 16 位，
    // 一面送出上一符号的尾部，一面装载下一符号，使各路在同一拍输出新字的第一组。
    wire [15:0] slices[0:4];
    genvar i;
    generate for(i=0;i<5;i=i+1) begin: channel
        reg [127+16*i:0] bank;
        always @(posedge clk) begin
            if(reset && i>=3) bank<=0;
            else if(advance) begin
                bank<=bank>>16;
                if(pop && lane_id==i) bank[16*i+:128]<=queue[rd[3:0]];
            end
        end
        assign slices[i]=bank[15:0];
    end endgenerate

    // 查表地址为 {五重复,路4,路3,路2,路1,路0}，输出 h=置位数-2 或置位数-3。
    // 三重复时忽略路 4、3。逐字节倒序，16 路跨两个字节，字节之间维持原顺序。
    localparam [63:0] H0=64'h6996966996969696;
    localparam [63:0] H1=64'h8117177e17171717;
    localparam [63:0] H2=64'h0117177f17171717;
    wire [159:0] plane[0:7];
    wire [7:0] en;
    reg [47:0] sample;
    reg advancing;
    always @(posedge clk) advancing<=!reset && (active!=0 || flush!=0);
    assign plane[0]={112'b0,sample};
    assign en[0]=advancing;
    genvar j;
    generate for(j=0;j<16;j=j+1) begin: counts
        localparam B=j^7;
        wire [5:0] addr={copies[2],slices[4][B],slices[3][B],slices[2][B],slices[1][B],slices[0][B]};
        always @(posedge clk) sample[3*j+:3]<={H2[addr],H1[addr],H0[addr]};
    end
    for(j=0;j<7;j=j+1) begin: steps
        hqc_tri_bfly #(.W(3+j),.STAGE(j)) b(
          clk,reset,en[j],plane[j][16*(3+j)-1:0],plane[j+1][16*(4+j)-1:0],en[j+1]);
        if(j<6) assign plane[j+1][159:16*(4+j)]=0;
    end endgenerate

    // 局部候选为 {幅值,四位下标,正号}。平局时取左侧，再跨向量保留先到的峰值。
    function automatic [13:0] earlier(input [13:0] a,input [13:0] b);
        earlier=a[13:5]>=b[13:5] ? a : b;
    endfunction
    reg [13:0] rank0[0:15],rank1[0:7],rank2[0:3],rank3[0:1],rank4;
    reg [16:0] peak;
    reg [4:0] pending;
    reg [2:0] chunk;
    generate for(j=0;j<16;j=j+1) begin: peak_lanes
        wire signed [9:0] v=plane[7][10*j+:10];
        wire [8:0] magnitude=v[9] ? -v : v;
        localparam [3:0] LANE=j;
        always @(posedge clk) rank0[j]<={magnitude,LANE,!v[9] && |v};
    end endgenerate
    integer k;
    wire [16:0] best=(chunk==0 || rank4[13:5]>peak[16:8]) ?
                     {rank4[13:5],chunk,rank4[4:0]} : peak;
    always @(posedge clk) begin
        for(k=0;k<8;k=k+1) rank1[k]<=earlier(rank0[2*k],rank0[2*k+1]);
        for(k=0;k<4;k=k+1) rank2[k]<=earlier(rank1[2*k],rank1[2*k+1]);
        for(k=0;k<2;k=k+1) rank3[k]<=earlier(rank2[2*k],rank2[2*k+1]);
        rank4<=earlier(rank3[0],rank3[1]);
        if(reset) begin
            pending<=0;chunk<=0;
            remain<=mode==0 ? 46 : mode==1 ? 56 : 90;
            valid<=0;last<=0;
        end else begin
            pending<={pending[3:0],en[7]};
            valid<=pending[4] && &chunk;
            last<=pending[4] && &chunk && remain==1;
            if(pending[4]) begin
                peak<=best;
                chunk<=chunk+1'b1;
                if(&chunk) begin symbol<={best[0],best[7:1]};remain<=remain-1'b1;end
            end
        end
    end
    // synthesis translate_off
    always @(posedge clk) if(!reset) begin
        if(take && queued>=16) $fatal(1,"RM overflow");
        if(pop && !queued) $fatal(1,"RM empty");
        if(last && (queued || todo || remain)) $fatal(1,"RM incomplete");
        if(en[7]) for(integer l=0;l<16;l=l+1)
            if($signed(plane[7][10*l+:10])>320 || $signed(plane[7][10*l+:10])< -320)
                $fatal(1,"RM coefficient out of range");
    end
    // synthesis translate_on
endmodule
