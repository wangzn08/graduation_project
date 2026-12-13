`timescale 1ns/1ps
module tb_funnel8_fold2;
    logic clk=0,rst_n=0;
    always #4 clk=~clk;
    wire clk_quad,clk_return,rst_quad,ready;
    wire rst=!rst_n || !ready;
    hqc_funnel_clock u_clock(.*);
    logic [7:0] in_valid=0;
    logic [127:0] in_low[0:7],in_high[0:7];
    logic [6:0] in_shift[0:7];
    logic [7:0] in_addr[0:7];
    wire [7:0] out_valid;
    wire [127:0] out_data[0:7];
    wire [7:0] out_addr[0:7];
    hqc_funnel8_fold2 dut(.*);
    wire [7:0] parallel_valid;
    wire [127:0] parallel_data[0:7];
    wire [7:0] parallel_addr[0:7];
    hqc_funnel8_parallel u_parallel(.clk,.rst,.in_valid,.in_low,.in_high,.in_shift,.in_addr,
        .out_valid(parallel_valid),.out_data(parallel_data),.out_addr(parallel_addr));
    logic [7:0] expected_valid[0:7],expected_addr[0:7][0:7];
    logic [127:0] expected_data[0:7][0:7];
    integer cycle=0,driven=0,checked=0;
    function automatic [127:0] reference_funnel(input [127:0] lo,hi,input [6:0] amount);
        logic [255:0] joined;
        joined={hi,lo};
        return 128'(joined>>amount);
    endfunction
    always @(negedge clk) begin
        #0.25;
        if(rst) in_valid=0;
        else begin
            in_valid=(driven%5==0) ? 8'hff:8'($urandom);
            for(integer b=0;b<8;b=b+1) begin
                in_low[b]={$urandom,$urandom,$urandom,$urandom};
                in_high[b]={$urandom,$urandom,$urandom,$urandom};
                in_shift[b]=7'(driven+17*b);
                in_addr[b]=8'(driven+31*b);
            end
            driven=driven+1;
        end
    end
    always @(posedge clk) begin
        #0.05;
        if(rst) cycle=0;
        else begin
            assert(out_valid===parallel_valid) else $fatal(1,"Folded/parallel valid mismatch");
            for(integer bank=0;bank<8;bank=bank+1) if(out_valid[bank])
                assert(out_data[bank]===parallel_data[bank] && out_addr[bank]===parallel_addr[bank])
                    else $fatal(1,"Folded/parallel payload mismatch");
            if(cycle<3) begin
                assert(out_valid==0) else $fatal(1,"Fold2 stale output after reset");
            end else begin
                assert(out_valid===expected_valid[(cycle-3)%8])
                    else $fatal(1,"Fold2 valid mismatch cycle=%0d got=%h expected=%h",cycle,out_valid,expected_valid[(cycle-3)%8]);
                for(integer b=0;b<8;b=b+1) if(out_valid[b]) begin
                    assert(out_data[b]===expected_data[(cycle-3)%8][b] &&
                           out_addr[b]===expected_addr[(cycle-3)%8][b])
                        else $fatal(1,"Fold2 data/tag mismatch cycle=%0d bank=%0d",cycle,b);
                    checked=checked+1;
                end
            end
            expected_valid[cycle%8]=in_valid;
            for(integer b=0;b<8;b=b+1) begin
                expected_data[cycle%8][b]=reference_funnel(in_low[b],in_high[b],in_shift[b]);
                expected_addr[cycle%8][b]=in_addr[b];
            end
            cycle=cycle+1;
        end
    end
    initial begin
        #110;
        for(integer restart=0;restart<8;restart=restart+1) begin
            rst_n=0;
            #($urandom_range(19,73)+0.375);
            rst_n=1;
            wait(ready);
            repeat(1300) @(posedge clk);
            #1.375;
        end
        assert(checked>40000) else $fatal(1,"Insufficient folded funnel coverage");
        $display("SIM RESULT: FOLD2 10400 core beats / 8 restarts PASSED checked=%0d",checked);
        $finish;
    end
    initial begin #2000000; $fatal(1,"Fold2 readiness timeout"); end
endmodule
