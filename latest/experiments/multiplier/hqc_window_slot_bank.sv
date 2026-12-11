// 作用：为 KEM 的 h、u、s 三个稠密操作数保存八种 16 位对齐窗口。
// 迭代：接入八路乘法器正式调度；三槽共用同一块深度 512 的窗口 RAM。
module hqc_window_slot_bank #(parameter BANK=0)(
    input wire clk,rst_n,we, input wire [7:0] wa, input wire [1:0] ws,rs,
    input wire [127:0] wd, input wire [4:0] row, input wire [6:0] offset,
    output wire [127:0] value
);
    function automatic [5:0] slot_row(input [1:0] slot,input [4:0] r);
        slot_row = r[4] ? {3'b110,slot,r[0]} : {slot,r[3:0]};
    endfunction
    reg [127:0] previous[3], first_word[3];
    always @(posedge clk) if(we) begin
        previous[ws] <= wd;
        if(wa==0) first_word[ws] <= wd;
    end
    wire [7:0] base = wa-1'b1;
    wire capture = we && wa>0 && wa<=138 && base[2:0]==BANK;
    wire [126:0] high = BANK==1 && wa==138 ? {first_word[ws][121:0],wd[4:0]} : wd[126:0];
    reg [254:0] window_bits;
    reg [5:0] dest;
    reg [2:0] phase;
    reg active;
    (* ram_style="block" *) reg [142:0] mem[0:511];
    reg [142:0] fetched;
    reg [3:0] fine;
    always @(posedge clk) begin
        fetched <= mem[{slot_row(rs,row),offset[6:4]}];
        fine <= offset[3:0];
        if(active && rst_n) mem[{dest,phase}] <= window_bits[142:0];
        if(!rst_n) active <= 0;
        else if(capture) begin
            window_bits <= {high,previous[ws]};
            dest <= slot_row(ws,base[7:3]);
            phase <= 0;
            active <= 1;
        end else if(active) begin
            window_bits <= window_bits >> 16;
            phase <= phase+1'b1;
            if(phase==7) active <= 0;
        end
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n && capture && active && phase!=7)
        $fatal(1,"Window write collision bank=%0d word=%0d slot=%0d phase=%0d",BANK,wa,ws,phase);
    // synthesis translate_on
    assign value = fetched >> fine;
endmodule
