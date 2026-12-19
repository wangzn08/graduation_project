// 作用：按上升沿前的存储内容检查四个同步读口，再更新独立的参考数组。
// 第三十三轮：全址扫描，区分空闲、同址碰撞、异址访问、双请求同址和异址优先。
`timescale 1ns/1ps
module tb_memory;
    reg clk=0, a, b;
    reg [9:0] r, x, y;
    reg [127:0] data_a, data_b;
    wire [511:0] q;
    hqc_memory_probe dut(
        .clk(clk),.we_a({4{a}}),.we_b({4{b}}),
        .rd({r,r,r[8:0],r[8:0]}),.wa({x,x,x[8:0],x[8:0]}),.wb({y,y,y[8:0],y[8:0]}),
        .da({4{data_a}}),.db({4{data_b}}),.q(q));
    always #5 clk=!clk;
    reg [127:0] small_ref[0:511], large_ref[0:1023];
    reg [127:0] old_small, old_large;
    reg [511:0] previous;
    reg [31:0] pattern;
    integer sweep, i, checked=0, idle=0, collide=0, priority_same=0, priority_diff=0;
    initial begin
        a=0; b=0;
        for(sweep=0;sweep<10;sweep=sweep+1) begin
            for(i=0;i<1024;i=i+1) begin
                @(negedge clk);
                previous=q;
                r=i; x=i; y=i;
                pattern=(sweep*1024+i+1)*32'h9e3779b9;
                data_a={pattern,~pattern,pattern^32'ha5a5a5a5,{pattern[8:0],pattern[31:9]}};
                data_b=~data_a;
                case(sweep)
                    0,5: begin a=1; b=0; end
                    1,9: begin a=0; b=0; end
                    2: begin a=0; b=1; end
                    3: begin a=1; b=0; x=i+17; end
                    4: begin a=0; b=1; y=i+31; end
                    6: begin a=1; b=1; end
                    7: begin a=1; b=1; y=i^1; end
                    8: begin a=1; b=1; x=i^1; end
                endcase
                #1;
                if(q!==previous) $fatal(1,"asynchronous change sweep=%0d addr=%0d",sweep,i);
                old_small=small_ref[r[8:0]];
                old_large=large_ref[r];
                @(posedge clk); #1;
                if(sweep!=0) begin
                    if(q!=={old_large,old_large,old_small,old_small})
                        $fatal(1,"read-first sweep=%0d addr=%0d",sweep,i);
                    checked=checked+1;
                    if(!a && !b) idle=idle+1;
                    if((a && r==x) || (!a && b && r==y)) collide=collide+1;
                    if(a && b && x==y) priority_same=priority_same+1;
                    if(a && b && x!=y) priority_diff=priority_diff+1;
                end
                // 只有 A 未使能才允许 B 的写入生效。
                if(b && !a) begin small_ref[y[8:0]]=data_b; large_ref[y]=data_b; end
                if(a) begin small_ref[x[8:0]]=data_a; large_ref[x]=data_a; end
            end
        end
        $display("MEMORY PASS instances=4 checked=%0d idle=%0d collisions=%0d both_same=%0d both_diff=%0d",
                 checked,idle,collide,priority_same,priority_diff);
        $finish;
    end
endmodule
