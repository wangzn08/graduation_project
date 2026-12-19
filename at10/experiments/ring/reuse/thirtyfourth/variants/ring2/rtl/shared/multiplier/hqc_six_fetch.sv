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
        for(genvar col=0;col<32;col=col+1)begin: column
            (* max_fanout=24 *) reg [6:0] page;
            always @(posedge clk)page<=wr_valid ? wr_page : pick[col] ? next_page : current;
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
