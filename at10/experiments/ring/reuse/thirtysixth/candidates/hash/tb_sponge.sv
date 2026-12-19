// 第 36 轮。与 theta 的挤出端逐拍对照，覆盖首字、跨轮边界、停顿及中断。
`timescale 1ns/1ps
module tb_sponge;
    reg clk=0,rst_n=0,start=0,shake=0,wide=0,valid=0,last=0,take=0;
    reg [2:0] size=0;
    reg [63:0] data=0;
    wire ready,avail,ready_old,avail_old;
    wire [63:0] word,word_old;
    integer frames=0, reads=0, stalls=0, checks=0;
    hqc_tri_sponge dut(.*);
    reference_sponge ref_dut(.ready(ready_old),.avail(avail_old),.word(word_old),.*);
    always #5 clk = !clk;
    always @(posedge clk) if(rst_n) begin
        if(ready!==ready_old || avail!==avail_old) $fatal(1,"control");
        if(avail) begin
            if(^word_old===1'bx || word!==word_old)
                $fatal(1,"word %0d lane %0d expected %h got %h",frames,dut.lane,word_old,word);
            if(take) reads++;
            else stalls++;
        end
        checks++;
    end
    task automatic frame(input integer kind, count, tail, goal);
        integer n,waits;
        begin
            shake=kind==0; wide=kind==2;
            valid=0; take=0; start=1;
            @(negedge clk);
            start=0; n=0;
            while(n<=count) begin
                valid=ready && $urandom_range(0,3)!=0;
                last=n==count;
                size=tail;
                data={$urandom,$urandom};
                if(last) data=data&((64'd1 << (8*tail))-1'b1);
                if(valid) n++;
                @(negedge clk);
            end
            valid=0; n=0; waits=0;
            while(n<goal) begin
                // 非吸收周期驱动 X，复用输入须阻断无效数据传播。
                last=1'bx; data=64'bx; size=3'bx;
                take=waits>=n%4;
                if(avail && take) begin
                    // 空消息首字另用 hashlib 的三组公开结果校验，小端显示。
                    if(!count && !n && !tail) case(kind)
                        0: if(word!==64'h138da80b2bddb946) $fatal(1,"SHAKE256");
                        1: if(word!==64'h66d71ebff8c6ffa7) $fatal(1,"SHA3-256");
                        2: if(word!==64'hc59a3aa2cc739fa6) $fatal(1,"SHA3-512");
                    endcase
                    n++; waits=0;
                end
                else if(avail) waits++;
                @(negedge clk);
            end
            take=0; frames++;
        end
    endtask
    integer k,i;
    initial begin
        repeat(4) @(negedge clk);
        rst_n=1;
        for(k=0;k<3;k++) begin
            for(i=0;i<8;i++) begin
                frame(k, i==0 ? 0 : (k==2 ? 9 : 17)*(i%3+1)+(i%3)-1, i, k==2 ? 21 : 39);
                if(i==1 || i==6) begin
                    rst_n=0; repeat(2) @(negedge clk); rst_n=1;
                end
            end
        end
        $display("PASS frames=%0d reads=%0d stalls=%0d checks=%0d",frames,reads,stalls,checks);
        $finish;
    end
    initial #2000000 $fatal(1,"timeout");
endmodule
