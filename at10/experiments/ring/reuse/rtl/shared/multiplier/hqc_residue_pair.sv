// 作用：HQC 三档按均分块内偏移分箱，每个非零位置仅使用一次。
// 迭代 1：固定 1024 位读窗，15 个待配槽，先输出双项，再按箱号追加单项。
// 位置允许空拍。最后一项后一个时钟给 start，再过 20 拍可组合读配对表。
module hqc_residue_pair(
    input wire clk, rst_n, put,
    input wire [1:0] mode,
    input wire [7:0] slot, weight,
    input wire [15:0] position,
    input wire start,
    input wire [6:0] addr,
    output wire [3:0] z,
    output wire [5:0] k0, k1, r0, r1,
    output wire two, active
);
    // 各档 K=19/38/61，b[k]=ceil(k*n/K)。k=floor(p*K/n)。
    // floor(65536*K/n) 分别为 70、69、69，截断乘积最多低估 1。
    reg [21:0] times68;
    reg [16:0] extra;
    reg [15:0] p1, p2, p3;
    wire [21:0] product = times68 + {5'd0, extra};
    reg [5:0] estimate, idx3, idx4;
    wire [31:0] b1 [0:63], b3 [0:63], b5 [0:63];
    genvar i;
    generate for (i=0; i<64; i=i+1) begin: boundaries
        localparam [15:0] a1=(i*17669+18)/19, c1=((i+1)*17669+18)/19;
        localparam [15:0] a3=(i*35851+37)/38, c3=((i+1)*35851+37)/38;
        localparam [15:0] a5=(i*57637+60)/61, c5=((i+1)*57637+60)/61;
        assign b1[i]={a1,c1};
        assign b3[i]={a3,c3};
        assign b5[i]={a5,c5};
    end endgenerate
    reg [15:0] lo3, hi3;
    reg [16:0] from_next;
    reg [9:0] from_base;
    reg [5:0] block5;
    reg [9:0] offset5;
    reg [4:0] valid, first, finish;
    always @(posedge clk) begin
        if (!rst_n) begin
            valid<=0; first<=0; finish<=0;
        end else begin
            valid <= {valid[3:0],put};
            first <= {first[3:0],put && slot==0};
            finish <= {finish[3:0],start};
        end
        p1 <= position;
        times68 <= {position,6'b0} + {4'b0,position,2'b0};
        extra <= mode==0 ? {position,1'b0} : {1'b0,position};
        p2 <= p1; estimate <= product[21:16];
        p3 <= p2; idx3 <= estimate;
        {lo3,hi3} <= mode==0 ? b1[estimate] : mode==1 ? b3[estimate] : b5[estimate];
        idx4 <= idx3;
        from_base <= p3[9:0] - lo3[9:0];
        from_next <= {1'b0,p3} - {1'b0,hi3};
        block5 <= from_next[16] ? idx4 : idx4 + 1'b1;
        offset5 <= from_next[16] ? from_base : from_next[9:0];
    end

    // 同箱第二次到达时取走原槽并发射一对。首项强制清空上一轮的占用位。
    (* ram_style="distributed" *) reg [11:0] pending [0:15];
    reg [15:0] occupied;
    reg drain;
    reg [3:0] scan;
    reg [6:0] count;
    wire [3:0] bin_id = drain ? scan : offset5[9:6];
    wire [15:0] mask = 16'b1 << bin_id;
    wire hit = occupied[bin_id] && !first[4];
    wire emit = (drain || valid[4]) && hit;
    wire [11:0] incoming = {block5,offset5[5:0]};
    (* ram_style="distributed" *) reg [28:0] pairs [0:81];
    always @(posedge clk) begin
        if (valid[4] && !hit) pending[bin_id] <= incoming;
        if (emit)
            pairs[count] <= {bin_id,pending[bin_id],drain ? 12'd0 : incoming,!drain};
        if (!rst_n) begin
            occupied<=0; drain<=0; scan<=0; count<=0;
        end else begin
            if (first[4] || (finish[4] && weight==0)) count <= 0;
            else if (emit) count <= count + 1'b1;
            if (first[4]) occupied <= mask;
            else if (valid[4]) occupied <= occupied ^ mask;
            else if (drain) occupied <= occupied & ~mask;
            if (finish[4]) begin
                drain <= weight!=0;
                scan <= 0;
            end else if (drain) begin
                if (scan==14) drain <= 0;
                scan <= scan + 1'b1;
            end
        end
    end

    assign active = addr < count;
    assign {z,k0,r0,k1,r1,two} = active ? pairs[addr] : 29'd0;

    // synthesis translate_off
    always @(posedge clk) if (rst_n) begin
        if (put && (slot>=150 || slot>=weight || mode>2)) $fatal(1,"residue slot");
        if (emit && count>=82) $fatal(1,"residue pair overflow");
        if (valid[4] && (drain || offset5[9:6]>=15)) $fatal(1,"residue bin");
    end
    // synthesis translate_on
endmodule
