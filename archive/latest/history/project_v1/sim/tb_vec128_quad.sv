`timescale 1ns/1ps
module tb_vec128_quad;
    logic clk=0,rst_n=0;
    always #4 clk=~clk;
    wire clk_fast,clk_quad,clk_snapshot,clk_return_lo,rst_fast,rst_quad,ready;
    hqc_sdp_clock u_clock(.*);
    logic [7:0] mul_re=0,mul_row[0:7];
    wire [7:0] mul_valid;
    wire [127:0] mul_data[0:7];
    logic scalar_re=0,scalar_we=0,aux_re=0;
    logic [2:0] scalar_bank=0,aux_bank=0;
    logic [7:0] scalar_row=0,aux_row=0;
    logic [127:0] scalar_wdata=0;
    wire scalar_valid,aux_valid;
    wire [127:0] scalar_data,aux_data;
    wire rst=!rst_n || !ready;
    hqc_vec128_sdp_bridge dut(.clk,.clk_fast(clk_quad),.rst,.rst_fast(rst_quad),
        .clk_snapshot,.clk_return_lo,.mul_re,.mul_row,.mul_valid,.mul_data,
        .scalar_re,.scalar_we,.scalar_bank,.scalar_row,.scalar_wdata,
        .scalar_valid,.scalar_data,.aux_re,.aux_bank,.aux_row,.aux_valid,.aux_data);
    function automatic [127:0] pattern(input int bank,input int row);
        return {32'h13579bdf^(row*139+bank),32'h2468ace0^(row*197+bank*7),
                32'hf0e1d2c3^(row*73+bank*11),32'h01234567^(row*31+bank*17)};
    endfunction
    logic [9:0] valid_pipe[0:3];
    logic [127:0] data_pipe[0:3][0:9];
    int seed=32'h71c0b321;
    initial begin
        for(int b=0;b<8;b++) mul_row[b]=0;
        for(int s=0;s<4;s++) valid_pipe[s]=0;
        #31; rst_n=1;
        wait(ready); repeat(8) @(negedge clk);
        // Write all rows once; read tests then use the same immutable image.
        for(int b=0;b<4;b++) for(int r=0;r<256;r++) begin
            scalar_we=1;scalar_bank=3'(b);scalar_row=8'(r);scalar_wdata=pattern(b,r);
            @(negedge clk);
        end
        scalar_we=0;
        repeat(8) @(negedge clk);
        for(int trial=0;trial<20004;trial++) begin
            for(int s=3;s>0;s--) begin
                valid_pipe[s]=valid_pipe[s-1];
                for(int k=0;k<10;k++) data_pipe[s][k]=data_pipe[s-1][k];
            end
            aux_re=(trial<20000) && 1'($random(seed));
            mul_re=(trial<20000 && !aux_re) ? 8'($random(seed)):8'd0;
            scalar_re=(trial<20000) && 1'($random(seed));
            scalar_bank={1'b0,2'($random(seed))};scalar_row=8'($random(seed));
            aux_bank={1'b0,2'($random(seed))};aux_row=8'($random(seed));
            valid_pipe[0]={aux_re,scalar_re,mul_re};
            for(int k=0;k<8;k++) begin
                mul_row[k]=8'($random(seed));
                data_pipe[0][k]=pattern(k%4,mul_row[k]);
            end
            data_pipe[0][8]=pattern(scalar_bank,scalar_row);
            data_pipe[0][9]=pattern(aux_bank,aux_row);
            @(posedge clk); #0.1;
            assert({aux_valid,scalar_valid,mul_valid}===valid_pipe[3])
                else $fatal(1,"quad valid alignment trial=%0d got=%h expected=%h",trial,
                    {aux_valid,scalar_valid,mul_valid},valid_pipe[3]);
            for(int k=0;k<10;k++) if(valid_pipe[3][k]) begin
                if(k<8) assert(mul_data[k]===data_pipe[3][k])
                    else $fatal(1,"quad lane data trial=%0d lane=%0d",trial,k);
                if(k==8) assert(scalar_data===data_pipe[3][k])
                    else $fatal(1,"quad scalar data trial=%0d",trial);
                if(k==9) assert(aux_data===data_pipe[3][k])
                    else $fatal(1,"quad aux data trial=%0d",trial);
            end
            @(negedge clk);
        end
        $display("QUAD MEMORY: 20000 continuous requests PASSED");
        $finish;
    end
    initial begin #1000000; $fatal(1,"quad test timeout"); end
endmodule
