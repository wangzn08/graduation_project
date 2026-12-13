// 作用：按五个 64 位列并行计算 Keccak，一行一拍完成列奇偶、rho/pi 暂存及 chi 写回。
// 迭代：20k LUT 版的五列状态各用一个 RAM；固定轮转以连线送到暂存字，复用五组行逻辑。
module hqc_keccak_row_engine(
    input wire clk,rst_n,permute, input wire [4:0] round_index,
    input wire clear,join_init,write_lane,replace_lane,
    input wire [4:0] write_addr,read_addr, input wire [63:0] write_data,
    output wire [63:0] read_data, output wire round_done
);
    localparam IDLE=0,PARITY=1,TWIST=2,CHI=3;
    reg [1:0] phase;
    reg [2:0] row;
    reg [63:0] parity[0:4];
    reg [63:0] rotated[0:24];
    wire [63:0] a[0:4], b[0:4], theta[0:4];
    wire [4:0] address=write_lane ? write_addr : read_addr;
    wire [2:0] x_addr=address%5;
    wire [2:0] y_addr=address/5;
    reg pad;
    wire [2:0] raddr=phase==IDLE ? y_addr : row;
    wire [2:0] waddr=phase==CHI ? row : y_addr;
    assign read_data=a[x_addr];
    assign round_done=phase==CHI && row==4;
    always @(posedge clk) begin
        if(clear) pad<=join_init;
        if(!rst_n) begin phase<=IDLE; row<=0; end
        else if(phase==IDLE) begin
            row<=0;
            if(permute) phase<=PARITY;
        end else if(!permute) begin phase<=IDLE; row<=0; end
        else if(row==4) begin
            row<=0;
            if(phase==PARITY) phase<=TWIST;
            else if(phase==TWIST) phase<=CHI;
            else phase<=IDLE;
        end else row<=row+1'b1;
    end
    function [5:0] rho;
        input integer lane;
        case(lane)
            0:rho=0; 1:rho=1; 2:rho=62; 3:rho=28; 4:rho=27;
            5:rho=36; 6:rho=44; 7:rho=6; 8:rho=55; 9:rho=20;
            10:rho=3; 11:rho=10; 12:rho=43; 13:rho=25; 14:rho=39;
            15:rho=41; 16:rho=45; 17:rho=15; 18:rho=21; 19:rho=8;
            20:rho=18; 21:rho=2; 22:rho=61; 23:rho=56; default:rho=14;
        endcase
    endfunction
    function [63:0] rc;
        input [4:0] r;
        case(r)
            0:rc=64'h1;1:rc=64'h8082;2:rc=64'h800000000000808a;3:rc=64'h8000000080008000;
            4:rc=64'h808b;5:rc=64'h80000001;6:rc=64'h8000000080008081;7:rc=64'h8000000000008009;
            8:rc=64'h8a;9:rc=64'h88;10:rc=64'h80008009;11:rc=64'h8000000a;
            12:rc=64'h8000808b;13:rc=64'h800000000000008b;14:rc=64'h8000000000008089;
            15:rc=64'h8000000000008003;16:rc=64'h8000000000008002;17:rc=64'h8000000000000080;
            18:rc=64'h800a;19:rc=64'h800000008000000a;20:rc=64'h8000000080008081;
            21:rc=64'h8000000000008080;22:rc=64'h80000001;default:rc=64'h8000000080008008;
        endcase
    endfunction
    genvar x,y;
    generate for(x=0;x<5;x=x+1) begin : g_column
        (* ram_style="distributed" *) reg [63:0] memory[0:7];
        reg [4:0] present;
        wire host_we=phase==IDLE && write_lane && x_addr==x;
        wire [63:0] padding=(x==4 && raddr==0) ? 64'h1f :
                            (x==1 && raddr==3) ? 64'h8000000000000000 : 64'b0;
        assign a[x]=present[raddr] ? memory[raddr] : pad ? padding : 64'b0;
        assign b[x]=rotated[row*5+x];
        wire [63:0] iota=(x==0 && row==0) ? rc(round_index) : 64'b0;
        wire [63:0] chi=b[x] ^ (~b[(x+1)%5] & b[(x+2)%5]) ^ iota;
        always @(posedge clk) begin
            if(phase==PARITY) parity[x]<=row==0 ? a[x] : parity[x]^a[x];
            if(phase==CHI || host_we)
                memory[waddr]<=phase==CHI ? chi : (replace_lane ? write_data : write_data^a[x]);
            if(clear) present<=host_we ? (5'b1<<y_addr) : 5'b0;
            else if(phase==CHI || host_we) present[waddr]<=1'b1;
        end
        assign theta[x]=a[x]^parity[(x+4)%5]^{parity[(x+1)%5][62:0],parity[(x+1)%5][63]};
        for(y=0;y<5;y=y+1) begin : g_rotation
            localparam R=rho(5*y+x), DEST=y+5*((2*x+3*y)%5);
            always @(posedge clk) if(phase==TWIST && row==y)
                rotated[DEST]<=(theta[x]<<R)|(theta[x]>>((64-R)%64));
        end
    end endgenerate
endmodule
