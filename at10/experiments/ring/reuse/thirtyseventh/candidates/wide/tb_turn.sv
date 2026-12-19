// 第 37 轮。遍历 64 种转量与两种有效状态，用 16 位标签检查所有位置和流水延迟。
module tb_turn;
    logic clk=0;
    logic enable;
    logic [5:0] turn;
    logic [1023:0] banks;
    wire [1023:0] shifted;
    hqc_six_coarse dut(.*);
    always #5 clk=~clk;
    integer cycle,i,t,p,idx;
    initial begin
        for(cycle=0;cycle<131;cycle++) begin
            @(negedge clk);
            enable=cycle[0];
            turn=cycle[6:1];
            for(i=0;i<64;i++)banks[16*i+:16]=64*cycle+i+1;
            @(posedge clk); #1;
            if(cycle>=3)begin
                t=cycle-3;
                for(i=0;i<64;i++)begin
                    idx=(i+(t>>1))%64;
                    p=(t%2) ? (t+1)*64+idx+1:0;
                    if(shifted[16*i+:16]!==p[15:0])$fatal(1,"t=%0d i=%0d got %0d expected %0d",t,i,shifted[16*i+:16],p);
                end
            end
        end
        $display("PASS 128 control states x 64 lanes");
        $finish;
    end
endmodule
