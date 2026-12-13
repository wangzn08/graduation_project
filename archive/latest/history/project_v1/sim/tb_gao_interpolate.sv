`timescale 1ns/1ps
module tb_gao_interpolate;
    localparam DIR="../../reports/wb_anchor_vectors";
    logic clk=0,rst_n=0,start=0,in_valid=0,peek=0;
    logic [7:0] in_symbol;
    logic [3:0] peek_address;
    wire in_ready,busy,done,peek_valid;
    wire [31:0] peek_data,mul_a,mul_b;
    logic [7:0] inputs[0:128*46-1];
    logic [31:0] expected[0:128*12-1];
    int cycles=0,first,maximum=0;
    always #5 clk=~clk;
    always @(posedge clk) cycles<=cycles+1;
    hqc_gao_interpolate #(.MATRIX_FILE({DIR,"/gao_matrix.mem"})) dut(
        .clk,.rst_n,.start,.in_symbol,.in_valid,.in_ready,.busy,.done,
        .peek,.peek_address,.peek_valid,.peek_data,.mul_a,.mul_b,.mul_product(32'd0));
    task automatic begin_frame;
        @(negedge clk); start=1;
        @(negedge clk); start=0;
    endtask
    task automatic send_symbol(input logic [7:0] value,input int pause_cycles);
        repeat(pause_cycles) @(negedge clk);
        while(!in_ready) @(negedge clk);
        in_symbol=value; in_valid=1;
        @(negedge clk); in_valid=0;
    endtask
    initial begin
        $readmemh({DIR,"/input_symbols.mem"},inputs);
        $readmemh({DIR,"/expected_interpolation.mem"},expected);
        repeat(3) @(negedge clk); rst_n=1;
        begin_frame(); send_symbol(inputs[0],0);
        repeat(4) @(negedge clk); rst_n=0;
        repeat(3) @(negedge clk); rst_n=1;
        if(busy || done || peek_valid) $fatal(1,"interpolator reset");
        for(int frame=0;frame<128;frame++) begin
            begin_frame(); first=cycles;
            for(int symbol=0;symbol<46;symbol++) send_symbol(inputs[46*frame+symbol],frame<64 ? 0 : (frame+symbol)%19);
            while(!done) @(negedge clk);
            if(frame<64 && cycles-first>maximum) maximum=cycles-first;
            for(int group=0;group<12;group++) begin
                peek=1; peek_address=4'(group);
                @(negedge clk);
                if(!peek_valid || peek_data!==expected[12*frame+group])
                    $fatal(1,"Gao interpolation frame=%0d group=%0d got=%08h want=%08h",frame,group,peek_data,expected[12*frame+group]);
            end
            peek=0; @(negedge clk);
        end
        $display("GAO INTERPOLATION: 128 C-checked frames PASSED CLEAR_AND_INTERPOLATE=%0d",maximum);
        $finish;
    end
    initial begin #20000000; $fatal(1,"interpolator timeout"); end
endmodule
