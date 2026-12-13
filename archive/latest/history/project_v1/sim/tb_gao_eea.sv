`timescale 1ns/1ps
module tb_gao_eea #(parameter int FRAME_COUNT=128,parameter bit EXTERNAL_ARITH=0);
    localparam DIR="../../reports/wb_anchor_vectors";
    logic clk=0,rst_n=0,start=0,load_valid=0,peek=0;
    logic [3:0] load_address,peek_address;
    logic [31:0] load_data;
    wire load_ready,busy,done,peek_valid;
    wire [31:0] peek_data,mul_a,mul_b,mul_product;
    wire [7:0] inverse_a,inverse_value;
    logic [31:0] inputs[0:FRAME_COUNT*12-1],expected[0:FRAME_COUNT*16-1];
    int cycles=0,first,fixed_cycles=-1;
    always #5 clk=~clk;
    always @(posedge clk) cycles<=cycles+1;
    if(EXTERNAL_ARITH) begin : g_external
        for(genvar lane=0;lane<4;lane++) begin : g_mul
            gf256_mul u_mul(.a(mul_a[8*lane +:8]),.b(mul_b[8*lane +:8]),.p(mul_product[8*lane +:8]));
        end
        gf256_inv u_inverse(.a(inverse_a),.inv(inverse_value));
    end else begin : g_unused
        assign mul_product=0; assign inverse_value=0;
    end
    hqc_gao_eea #(.MODULUS_FILE({DIR,"/gao_modulus.mem"}),.EXTERNAL_ARITH(EXTERNAL_ARITH)) dut(
        .clk,.rst_n,.start,.load_valid,.load_address,.load_data,.load_ready,.busy,.done,
        .peek,.peek_address,.peek_valid,.peek_data,.mul_a,.mul_b,.mul_product,
        .inverse_a,.inverse_value);
    task automatic load_frame(input int frame);
        @(negedge clk); start=1;
        @(negedge clk); start=0;
        for(int group=0;group<16;group++) begin
            if(!load_ready) $fatal(1,"Gao load backpressure");
            load_valid=1; load_address=4'(group); load_data=group<12 ? inputs[12*frame+group] : 32'd0;
            @(negedge clk);
        end
        load_valid=0;
    endtask
    initial begin
        $readmemh({DIR,"/expected_interpolation.mem"},inputs);
        $readmemh({DIR,"/expected_gao_row.mem"},expected);
        repeat(3) @(negedge clk); rst_n=1;
        load_frame(0); repeat(100) @(negedge clk); rst_n=0;
        repeat(3) @(negedge clk); rst_n=1;
        if(busy || done || peek_valid) $fatal(1,"Gao reset");
        for(int frame=0;frame<FRAME_COUNT;frame++) begin
            load_frame(frame); first=cycles;
            while(!done && cycles-first<2000) @(negedge clk);
            if(!done) $fatal(1,"Gao EEA timeout");
            if(fixed_cycles<0) fixed_cycles=cycles-first;
            if(cycles-first!=fixed_cycles) $fatal(1,"Gao data-dependent EEA cycle count");
            for(int group=0;group<16;group++) begin
                peek=1; peek_address=4'(group); @(negedge clk);
                if(!peek_valid || peek_data!==expected[16*frame+group])
                    $fatal(1,"Gao EEA frame=%0d group=%0d got=%08h want=%08h",frame,group,peek_data,expected[16*frame+group]);
            end
            peek=0; @(negedge clk);
        end
        $display("GAO EEA: %0d C-checked rows PASSED POST_LOAD=%0d",FRAME_COUNT,fixed_cycles);
        $finish;
    end
    initial begin #(FRAME_COUNT*20000); $fatal(1,"Gao EEA global timeout"); end
endmodule
