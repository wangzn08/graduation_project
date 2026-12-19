// 第 37 轮。回放 736 位拼字和 896 位整字输出对 RM 队列的节拍压力。
// 依次给出每档解密使用的有效字，PKE 末尾高位填充字不送入 RM。
module tb_rm_fifo;
    reg clk=0, rst_n=0, start=0, take=0;
    reg [1:0] mode=0;
    reg [127:0] data=0;
    wire valid, last;
    wire [7:0] symbol;
    hqc_tri_rm dut(.*);
    always #5 clk=~clk;

    integer full,m,period,words,symbols,tick,burst,given,got,peak;
    initial begin
        repeat (10) @(negedge clk);
        rst_n=1;
        for (full=0; full<2; full++) begin
            for (m=0; m<3; m++) begin
                mode=m;
                // 解密用稀疏重量 67、101、132，逐行槽数为 ceil(w/2)+2。
                period=m==0 ? 36 : m==1 ? 53 : 68;
                words=m==0 ? 138 : m==1 ? 280 : 450;
                symbols=m==0 ? 46 : m==1 ? 56 : 90;
                start=1;
                @(negedge clk);
                start=0;
                given=0; got=0; peak=0;
                for (tick=0; tick<7000 && got<symbols; tick++) begin
                    burst=full ? 7 : ((tick/period)%4==0 ? 5 : 6);
                    take=given<words && tick%period<burst;
                    data=take ? {4{given}} : 0;
                    if (take) given++;
                    @(negedge clk);
                    if (dut.queued>peak) peak=dut.queued;
                    if (valid) got++;
                    if (last!==(got==symbols)) $fatal(1,"RM end");
                end
                if (given!=words || got!=symbols || dut.queued!==0 || peak==0 || peak>64)
                    $fatal(1,"FIFO protocol");
                $display("FIFO %0d %0d %0d %0d %0d %0d",full,2*m+1,period,given,got,peak);
                take=0;
                @(negedge clk);
            end
        end
        $display("RM FIFO PASS");
        $finish;
    end
endmodule
