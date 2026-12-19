// 第三十六轮。两列成对选择页地址，保留原位面、读写端口与寄存边界。
// 作用：两份六库同步写窗口，允许独立寻址，输入和发射不重叠。
// 第三十四轮。每份按 6 × 128 位写，按 32 × 24 位读。三档均不复制时钟。
module hqc_six_fetch(
    input wire clk,rst,start,wr_valid,input wire [127:0] wr_data,
    input wire [45:0] cache_addr_a,cache_addr_b,
    output wire [767:0] cache_data_a,cache_data_b
);
    reg [2:0] wr_part;
    // 二版。每个写页地址驱动至多八组读写地址选择，缩短跨阵列的走线。
    (* max_fanout=8 *) reg [6:0] wr_page;
    reg [5:0] pending;
    (* max_fanout=64 *) reg [127:0] delayed;
    always @(posedge clk)begin
        if(rst || start)begin
            wr_part<=0;
            wr_page<=0;
        end else if(wr_valid)begin
            wr_part<=wr_part==5 ? 0 : wr_part+1'b1;
            if(wr_part==5)wr_page<=wr_page+1'b1;
            delayed<=wr_data;
        end
        pending<=wr_valid && !rst ? (6'b1<<wr_part) : 0;
    end
    for(genvar g=0;g<2;g=g+1)begin: reader
        wire [6:0] current,next_page;
        wire [31:0] pick;
        wire [767:0] word;
        assign {current,next_page,pick}=g==0 ? cache_addr_a:cache_addr_b;
        // 写入时让两个公共页号均等于 wr_page，并屏蔽尚未有效的读选择。
        wire [6:0] lo_page=wr_valid ? wr_page : current;
        wire [6:0] hi_page=wr_valid ? wr_page : next_page;
        wire [31:0] select_page=wr_valid ? 32'b0 : pick;
        wire [6:0] address[0:31];
        for(genvar pair_id=0;pair_id<16;pair_id=pair_id+1)begin: pair_select
            localparam integer C=2*pair_id;
            for(genvar bit_id=0;bit_id<7;bit_id=bit_id+1)begin: page_bit
                // O5=I2?I1:I0，O6=I3?I1:I0，两个地址位共用一个物理 LUT。
                LUT6_2 #(.INIT(64'hCCAACCAACACACACA)) pair_lut(
                    .I0(lo_page[bit_id]),.I1(hi_page[bit_id]),
                    .I2(select_page[C]),.I3(select_page[C+1]),.I4(1'b1),.I5(1'b1),
                    .O5(address[C][bit_id]),.O6(address[C+1][bit_id]));
            end
        end
        for(genvar col=0;col<32;col=col+1)begin: column
            (* max_fanout=24 *) reg [6:0] page;
            always @(posedge clk)page<=address[col];
            // synthesis translate_off
            always @(posedge clk)if(!rst && (wr_valid || (^(cache_addr_a^cache_addr_b)!==1'bx)))
                if(address[col]!==(wr_valid ? wr_page : pick[col] ? next_page : current))
                    $fatal(1,"packed page mismatch");
            // synthesis translate_on
            // 每个端口的地址在写入时也为读地址。一个物理位面只需一个 128×1 单口。
            for(genvar lane=0;lane<3;lane=lane+1)begin: octet
                localparam integer BYTE=col*3+lane;
                localparam integer BANK=BYTE/16;
                localparam integer LO=8*(BYTE%16);
                (* ram_style="distributed" *) reg [7:0] mem[0:127];
                always @(posedge clk)if(pending[BANK])mem[page]<=delayed[LO+:8];
                assign word[8*BYTE+:8]=mem[page];
            end
        end
        if(g==0)assign cache_data_a=word;
        else assign cache_data_b=word;
    end
    // synthesis translate_off
    always @(posedge clk)if(!rst && wr_valid && wr_page>76)$fatal(1,"page overflow");
    // synthesis translate_on
endmodule
