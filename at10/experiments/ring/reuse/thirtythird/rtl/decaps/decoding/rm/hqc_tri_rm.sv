// 作用：三档 RM 译码，128 位输入，16 字 FIFO，按符号输出译码字节。
// 第十五轮：把下一组的出队许可提前一拍寄存。各通道独立装载，无需全局移位使能。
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
    reg [2:0] copies;
    reg [6:0] todo,remain;
    reg [3:0] rd,wr;
    (* ram_style="distributed" *) reg [127:0] queue[0:15];
    reg [4:0] queued;
    reg [3:0] active;
    reg [2:0] flush;

    // 空闲沿观察本拍写入后的占用。上一组还差 c+1 个向量时，可预约下一沿首次读。
    // 连续读 c 拍无需重判。末读令 active 回到 8，故末读的下一沿必定不读。
    reg pop;
    (* max_fanout=40, shreg_extract="no" *) reg [4:0] grant;
    wire enough=(queued>=copies) || (take && queued==copies-1'b1);
    wire reserve=!pop && todo!=0 && active<=(copies[2] ? 6 : 4) && enough;
    always @(posedge clk) begin
        if(reset) begin
            rd<=0;wr<=0;queued<=0;active<=0;flush<=0;
            pop<=0;grant<=0;
            copies<=mode==0 ? 3 : 5;
            todo<=!rst_n ? 0 : mode==0 ? 46 : mode==1 ? 56 : 90;
        end else begin
            grant<={reserve && copies[2],grant[4],grant[3] || (reserve && !copies[2]),grant[2:1]};
            pop<=reserve || (|grant[4:1]);
            if(take) begin queue[wr]<=data;wr<=wr+1'b1;end
            if(pop) rd<=rd+1'b1;
            if(take!=pop) queued<=take ? queued+1'b1 : queued-1'b1;
            if(active!=0) begin
                active<=active-1'b1;
                if(active==1 && !todo) flush<=7;
            end else if(flush!=0) flush<=flush-1'b1;
            if(grant[0]) begin
                active<=8;
                todo<=todo-1'b1;
            end
        end
    end

    // 每路只需本地装载许可。低端另留 i 组 16 位，一直移位，空拍不取样。
    // 最高 16 位每次装载后保持至下次覆盖，避免将宽移位的补零映射到复位端。
    wire [15:0] slices[0:4];
    genvar i;
    generate for(i=0;i<5;i=i+1) begin: channel
        reg [127+16*i:0] bank;
        always @(posedge clk) begin
            if(grant[i]) bank[16*i+:128]<=queue[rd];
            else bank[16*i+:112]<=bank[16*i+16+:112];
        end
        if(i>0) always @(posedge clk) bank[16*i-1:0]<=bank[16*i+15:16];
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
        wire [5:0] addr={copies[2],copies[2] && slices[4][B],copies[2] && slices[3][B],slices[2][B],slices[1][B],slices[0][B]};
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
        if(pop!==(grant!=0) || (grant & (grant-1'b1))!=0) $fatal(1,"RM one-hot");
        if(queued[3:0]!==wr-rd) $fatal(1,"RM FIFO count");
        if(take && queued>=16) $fatal(1,"RM overflow");
        if(pop && !queued) $fatal(1,"RM empty");
        if(last && (queued || todo || remain)) $fatal(1,"RM incomplete");
        if(en[7]) for(integer l=0;l<16;l=l+1)
            if($signed(plane[7][10*l+:10])>320 || $signed(plane[7][10*l+:10])< -320)
                $fatal(1,"RM coefficient out of range");
    end
    // synthesis translate_on
endmodule
