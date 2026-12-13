`timescale 1ns/1ps
module tb_gao_recover #(parameter int FRAME_COUNT=128);
    localparam DIR="../../reports/wb_anchor_vectors";
    logic clk=0,rst_n=0,start=0,load_valid=0,out_ready=0;
    logic [3:0] load_address;
    logic [31:0] load_data;
    wire load_ready,busy,out_valid,uncorrectable,done;
    wire [127:0] message;
    wire [31:0] mul_a,mul_b,mul_product;
    wire [7:0] inverse_a,inverse_value;
    logic [31:0] rows[0:FRAME_COUNT*16-1];
    logic [127:0] expected[0:FRAME_COUNT-1];
    logic status[0:FRAME_COUNT-1];
    int cycles=0,first,fixed_cycles=-1;
    always #5 clk=~clk;
    always @(posedge clk) cycles<=cycles+1;
    for(genvar lane=0;lane<4;lane++) begin : g_mul
        gf256_mul u_mul(.a(mul_a[8*lane +:8]),.b(mul_b[8*lane +:8]),.p(mul_product[8*lane +:8]));
    end
    gf256_inv u_inverse(.a(inverse_a),.inv(inverse_value));
    hqc_gao_recover #(.OUTPUT_METADATA_FILE({DIR,"/output_metadata.mem"})) dut(.*);
    task automatic load_frame(input int frame);
        @(negedge clk); start=1;
        @(negedge clk); start=0;
        for(int group=0;group<16;group++) begin
            if(!load_ready) $fatal(1,"Gao recovery load backpressure");
            load_valid=1; load_address=4'(group); load_data=rows[16*frame+group];
            @(negedge clk);
        end
        load_valid=0;
    endtask
    initial begin
        $readmemh({DIR,"/expected_gao_row.mem"},rows);
        $readmemh({DIR,"/expected_message.mem"},expected);
        $readmemh({DIR,"/expected_status.mem"},status);
        repeat(3) @(negedge clk); rst_n=1;
        load_frame(0); repeat(40) @(negedge clk); rst_n=0;
        repeat(3) @(negedge clk); rst_n=1;
        if(busy || done || out_valid) $fatal(1,"Gao recovery reset");
        for(int frame=0;frame<FRAME_COUNT;frame++) begin
            load_frame(frame); first=cycles;
            while(!out_valid && cycles-first<1000) @(negedge clk);
            if(!out_valid || message!==expected[frame] || uncorrectable!==status[frame])
                $fatal(1,"Gao recovery frame=%0d got=%032h/%b want=%032h/%b",frame,message,uncorrectable,expected[frame],status[frame]);
            if(fixed_cycles<0) fixed_cycles=cycles-first;
            if(cycles-first!=fixed_cycles) $fatal(1,"Gao recovery data-dependent timing");
            repeat(7) begin
                @(negedge clk);
                if(!out_valid || message!==expected[frame] || uncorrectable!==status[frame] || done)
                    $fatal(1,"Gao recovery output stall");
            end
            out_ready=1; @(negedge clk); out_ready=0;
            if(!done || busy) $fatal(1,"Gao recovery completion");
        end
        $display("GAO RECOVERY: %0d C/Gao bounded cases PASSED POST_LOAD=%0d",FRAME_COUNT,fixed_cycles);
        $finish;
    end
    initial begin #(FRAME_COUNT*15000); $fatal(1,"Gao recovery global timeout"); end
endmodule
