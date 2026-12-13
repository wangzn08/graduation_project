`timescale 1ns/1ps
module tb_wb_anchor;
    localparam DIR="../../reports/wb_anchor_vectors";
    logic clk=0,rst_n=0,start=0,in_valid=0,read_valid=0;
    logic [7:0] in_symbol;
    logic [4:0] read_base;
    wire in_ready,busy,done,read_ready,read_done;
    wire [31:0] mul_a,mul_b,mul_product,read_data;
    logic [7:0] inputs [0:128*46-1],expected [0:128*30-1];
    longint cycles=0;
    always #5 clk=~clk;
    always @(posedge clk) cycles<=cycles+1;
    hqc_wb_anchor #(.MATRIX_FILE({DIR,"/anchor_matrix.mem"}),
        .METADATA_FILE({DIR,"/point_metadata.mem"})) dut(.*);
    for(genvar lane=0;lane<4;lane++) begin : g_shared
        gf256_mul u_mul(.a(mul_a[8*lane +:8]),.b(mul_b[8*lane +:8]),.p(mul_product[8*lane +:8]));
    end
    task automatic begin_frame;
        begin
            @(negedge clk); start=1;
            @(negedge clk); start=0; #1;
            if(!in_ready || read_ready) $fatal(1,"anchor initialization failed");
        end
    endtask
    task automatic send_symbol(input logic [7:0] value);
        longint accepted;
        begin
            repeat($urandom_range(0,4)) @(negedge clk);
            @(negedge clk); in_symbol=value; in_valid=1;
            while(!in_ready) @(negedge clk);
            @(posedge clk); accepted=cycles;
            @(negedge clk); in_valid=0;
            while(busy && cycles-accepted<30) @(negedge clk);
            if(cycles-accepted!=11) $fatal(1,"anchor service mismatch got=%0d",cycles-accepted);
        end
    endtask
    initial begin
        $readmemh({DIR,"/input_symbols.mem"},inputs);
        $readmemh({DIR,"/expected_anchor.mem"},expected);
        repeat(4) @(negedge clk); rst_n=1;
        begin_frame();
        @(negedge clk); in_symbol=17; in_valid=1;
        @(negedge clk); in_valid=0;
        repeat(4) @(negedge clk); rst_n=0;
        repeat(3) @(negedge clk); rst_n=1;
        repeat(2) @(negedge clk);
        if(in_ready || read_ready || busy) $fatal(1,"anchor reset failed");
        for(int frame=0;frame<128;frame++) begin
            begin_frame();
            for(int j=0;j<16;j++) send_symbol(inputs[46*frame+j]);
            if(!done || !read_ready || in_ready) $fatal(1,"anchor completion failed");
            // Every rotation, including out-of-range padding in the last word.
            for(int base=0;base<30;base++) begin
                @(negedge clk); read_base=base; read_valid=1;
                @(negedge clk);
                if(!read_done) $fatal(1,"missing anchor read response");
                for(int lane=0;lane<4;lane++) begin
                    logic [7:0] want;
                    want=base+lane<30 ? expected[30*frame+base+lane] : 8'd0;
                    if(read_data[8*lane +:8]!==want)
                        $fatal(1,"anchor mismatch frame=%0d base=%0d lane=%0d got=%02h exp=%02h",
                               frame,base,lane,read_data[8*lane +:8],want);
                end
                read_valid=0;
            end
        end
        $display("WB ANCHOR: 128 C-checked frames / 2048 symbols PASSED");
        $display("WB ANCHOR: 11-cycle service and 3840 rotated reads PASSED");
        $finish;
    end
    initial begin #10000000; $fatal(1,"anchor timeout"); end
endmodule
