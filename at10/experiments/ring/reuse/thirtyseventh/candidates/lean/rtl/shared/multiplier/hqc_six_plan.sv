// 第 37 轮。单读对照，按输入顺序逐项发射，保留支撑表复用接口。
// 作用：三档只存一份位置表，单个读口每拍取一项，不分桶。最后一项写完即可启动。
module hqc_six_plan(
    input wire clk,rst,start,pos_valid,
    input wire [7:0] weight,
    input wire [15:0] pos,input wire [7:0] index,
    output reg [15:0] a,output reg done
);
    reg [7:0] wr,limit;
    (* ram_style="distributed" *) reg [15:0] slots[0:149];
    always @(posedge clk)begin
        if(rst || start)begin
            wr<=0;
            limit<=weight-1'b1;
            done<=0;
        end else if(pos_valid)begin
            slots[wr]<=pos;
            wr<=wr+1'b1;
            if(wr==limit)done<=1;
        end
        a<=slots[index];
    end
endmodule
