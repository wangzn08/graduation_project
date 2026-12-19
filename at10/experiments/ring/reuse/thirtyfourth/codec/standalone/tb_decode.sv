// 第三十四轮。只连接公开端口，用相同激励核对 RTL 与布线后功能网表。
// start 为第 0 拍。上升沿送入激励，随后下降沿核对输出及复位响应。
`timescale 1ns/1ps
module tb_decode;
    reg clk=0, rst_n=0, start=0, take=0;
    reg [1:0] mode=0;
    reg [127:0] data=0;
    wire valid, last;
    wire [4:0] address;
    wire [7:0] octet;
    hqc_tri_decode dut(.*);
    always #5 clk=~clk;

    integer arrivals[0:449];
    reg [127:0] words[0:449];
    reg [255:0] expected;
    integer f, frames, frame, m, n, k, end_tick, cut, pass, stop, t, i, put, got, resets=0;
    initial begin
        #5000000 $fatal(1,"timeout");
    end
    initial begin
        f=$fopen("vectors.txt","r");
        if(!f || $fscanf(f,"%d",frames)!=1 || frames<=0) $fatal(1,"vectors");
        wait(glbl.GSR===1'b1);
        wait(glbl.GSR===1'b0);
        repeat(4) @(negedge clk);
        if({valid,last}!==2'b00) $fatal(1,"startup");
        $display("STARTUP gsr=1_to_0 reset=4");
        for(frame=0;frame<frames;frame++) begin
            if($fscanf(f,"%d %d %d %d %d %h",m,n,k,end_tick,cut,expected)!=6)
                $fatal(1,"header");
            for(i=0;i<n;i++)
                if($fscanf(f,"%d %h",arrivals[i],words[i])!=2) $fatal(1,"word");
            for(pass=(cut<0);pass<2;pass++) begin
                rst_n=1; start=1; mode=m; take=0;
                @(negedge clk);
                if({valid,last}!==2'b00) $fatal(1,"launch");
                start=0; mode=3; put=0; got=0;
                stop=pass ? end_tick : cut;
                for(t=1;t<=stop;t++) begin
                    take=(put<n && arrivals[put]==t);
                    data=take ? words[put] : {4{32'hdeadbeef}};
                    put=put+take;
                    @(negedge clk);
                    if(valid!==(t>end_tick-k) || last!==(t==end_tick))
                        $fatal(1,"timing frame=%0d t=%0d valid=%b last=%b",frame,t,valid,last);
                    if(valid) begin
                        if(address!==k-1-got || octet!==expected[address*8+:8])
                            $fatal(1,"message frame=%0d t=%0d index=%0d octet=%h",frame,t,got,octet);
                        $display("BYTE %0d %0d %0d %0d %02h %0d",frame,pass,t,address,octet,last);
                        got++;
                    end
                end
                take=0;
                if(!pass) begin
                    rst_n=0;
                    repeat(2) begin
                        @(negedge clk);
                        if({valid,last}!==2'b00) $fatal(1,"reset");
                    end
                    $display("RESET %0d %0d %0d %0d",frame,cut,put,got);
                    resets++;
                end else begin
                    if(put!=n || got!=k) $fatal(1,"incomplete frame");
                    $display("FRAME %0d %0d %0d %0d %0d %0d %0d %0d",frame,m,put,got,
                             arrivals[0],arrivals[n-1],end_tick-k+1,end_tick);
                end
            end
        end
        repeat(32) begin
            @(negedge clk);
            if({valid,last}!==2'b00) $fatal(1,"trailing output");
        end
        $display("PASS frames=%0d resets=%0d idle=32",frames,resets);
        $finish;
    end
endmodule
