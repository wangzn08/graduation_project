`timescale 1ns/1ps
module tb_wb_stream_front;
    localparam DIR="../../reports/wb_anchor_vectors";
    logic clk=0,rst_n=0,start=0,in_valid=0,coefficient_read=0,anchor_read=0;
    logic [7:0] in_symbol;
    logic [4:0] coefficient_address,anchor_base;
    wire in_ready,busy,done,coefficient_ready,coefficient_valid,winner_row,anchor_ready,anchor_valid;
    wire [31:0] coefficient_data,anchor_data;
    wire [4:0] queued_symbols;
    wire [31:0] shared_mul_a,shared_mul_b;
    wire [7:0] shared_inverse_a;
    wire [31:0] shared_mul_product=0;
    wire [7:0] shared_inverse_value=0;
    logic [7:0] inputs [0:128*46-1],anchors [0:128*30-1];
    logic [31:0] expected [0:128*32-1];
    longint cycles=0;
    int fixed_tail=-1,peak_queue=0;
    always #5 clk=~clk;
    always @(posedge clk) begin
        cycles<=cycles+1;
        if(rst_n && int'(queued_symbols)>peak_queue) peak_queue=int'(queued_symbols);
    end
    hqc_wb_stream_front #(.MATRIX_FILE({DIR,"/anchor_matrix.mem"}),
        .METADATA_FILE({DIR,"/point_metadata.mem"})) dut(.*);
    task automatic begin_frame;
        begin
            @(negedge clk); start=1;
            @(negedge clk); start=0; #1;
            if(!in_ready || coefficient_ready) $fatal(1,"stream initialization");
        end
    endtask
    task automatic send(input logic [7:0] symbol_value,output longint accepted);
        begin
            @(negedge clk); in_symbol=symbol_value; in_valid=1;
            while(!in_ready) @(negedge clk);
            @(posedge clk); accepted=cycles;
            @(negedge clk); in_valid=0;
        end
    endtask
    task automatic abort_frame(input bit in_basis);
        longint unused;
        begin
            begin_frame();
            for(int j=0;j<(in_basis ? 20 : 1);j++) send(inputs[j],unused);
            if(in_basis) while(!dut.basis_busy) @(negedge clk);
            else repeat(3) @(negedge clk);
            rst_n=0; in_valid=0;
            repeat(3) @(negedge clk); rst_n=1;
            repeat(2) @(negedge clk);
            if(busy || in_ready || coefficient_ready || queued_symbols!=0) $fatal(1,"stream reset");
        end
    endtask
    initial begin
        $readmemh({DIR,"/input_symbols.mem"},inputs);
        $readmemh({DIR,"/expected_anchor.mem"},anchors);
        $readmemh({DIR,"/expected_basis.mem"},expected);
        repeat(4) @(negedge clk); rst_n=1;
        abort_frame(0); abort_frame(1);
        for(int frame=0;frame<128;frame++) begin
            longint last_input;
            int rank_expected[0:1];
            begin_frame();
            for(int j=0;j<46;j++) begin
                send(inputs[46*frame+j],last_input);
                if(frame<64 && j<45) repeat(14) @(negedge clk);
                else if(frame>=96) repeat($urandom_range(0,20)) @(negedge clk);
            end
            while(!done && cycles-last_input<3000) @(negedge clk);
            if(!done || !coefficient_ready || busy || queued_symbols!=0) $fatal(1,"stream completion");
            if(frame<64) begin
                if(fixed_tail<0) fixed_tail=int'(cycles-last_input);
                if(cycles-last_input!=fixed_tail) $fatal(1,"data-dependent stream tail");
            end
            for(int row=0;row<2;row++) begin
                int dq,de,weight;
                dq=-1; de=-1;
                for(int k=0;k<32;k++) begin
                    if(expected[32*frame+k][16*row +:8]!=0) dq=k;
                    if(expected[32*frame+k][16*row+8 +:8]!=0) de=k;
                end
                weight=de<0 ? -100 : de-1;
                rank_expected[row]=2*(dq>weight ? dq : weight)+(weight>=dq);
            end
            if(winner_row!==(rank_expected[0]>rank_expected[1])) $fatal(1,"winner mismatch");
            for(int k=0;k<31;k++) begin
                @(negedge clk); coefficient_read=1; coefficient_address=k;
                @(negedge clk);
                if(!coefficient_valid || coefficient_data!==expected[32*frame+k])
                    $fatal(1,"basis mismatch frame=%0d k=%0d got=%08h exp=%08h",frame,k,coefficient_data,expected[32*frame+k]);
                coefficient_read=0;
            end
            for(int base=0;base<30;base+=4) begin
                @(negedge clk); anchor_read=1; anchor_base=base;
                @(negedge clk);
                if(!anchor_valid) $fatal(1,"anchor response missing");
                for(int lane=0;lane<4;lane++)
                    if(anchor_data[8*lane +:8] !== (base+lane<30 ? anchors[30*frame+base+lane] : 8'd0))
                        $fatal(1,"stream anchor mismatch");
                anchor_read=0;
            end
        end
        $display("WB STREAM FRONT: 128 C-checked frames PASSED");
        $display("WB STREAM FRONT: GAP16_TAIL=%0d PEAK_QUEUE=%0d",fixed_tail,peak_queue);
        $finish;
    end
    initial begin #20000000; $fatal(1,"stream timeout"); end
endmodule
