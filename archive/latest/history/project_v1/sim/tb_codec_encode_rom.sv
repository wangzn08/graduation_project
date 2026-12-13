`timescale 1ns/1ps
module tb_codec_encode_rom;
    logic clk=0,rst_n=0,start=0,in_valid=0,in_last=1,out_ready=0;
    logic [127:0] in_word;
    wire in_ready,out_valid,out_last,busy,done;
    wire [127:0] out_word;
    wire [15:0] out_keep;
    logic [127:0] message[0:0],expected[0:137];
    int clocks=0,max_clocks=0;
    always #5 clk=~clk;
    always @(posedge clk) clocks<=clocks+1;
    hqc_codec_encode_rom dut(.clk,.rst_n,.start,.in_word,.in_keep(16'hffff),
        .in_valid,.in_last,.in_ready,.out_word,.out_keep,.out_valid,.out_last,.out_ready,.busy,.done);
    task automatic begin_frame;
        @(negedge clk); start=1;
        @(negedge clk); start=0; in_valid=1; in_word=message[0];
        while(!in_ready) @(negedge clk);
        @(negedge clk); in_valid=0;
    endtask
    initial begin
        string prefix;
        int first,tick,word_index;
        logic held;
        logic [127:0] held_word;
        logic [15:0] held_keep;
        logic held_last;
        repeat(4) @(negedge clk); rst_n=1;
        message[0]=128'h123456789abcdef;
        begin_frame(); repeat(10) @(negedge clk);
        rst_n=0; @(negedge clk); rst_n=1; @(negedge clk);
        if(busy || out_valid || done) $fatal(1,"ROM encoder abort");
        for(int frame=0;frame<100;frame++) begin
            prefix=$sformatf("../module_vectors/codec/case_%0d%0d%0d",frame/100,(frame/10)%10,frame%10);
            $readmemh({prefix,"_message.mem"},message);
            $readmemh({prefix,"_codec_expected.mem"},expected);
            first=clocks; begin_frame(); tick=0; word_index=0; held=0;
            while(!done && tick<1000) begin
                @(negedge clk); out_ready=(tick+frame)%5!=2;
                if(held && (!out_valid || out_word!==held_word || out_keep!==held_keep || out_last!==held_last))
                    $fatal(1,"ROM encoder output changed under backpressure");
                held=out_valid && !out_ready;
                if(held) begin held_word=out_word; held_keep=out_keep; held_last=out_last; end
                if(out_valid && out_ready) begin
                    if(word_index<138) begin
                        if(out_word!==expected[word_index] || out_keep!==16'hffff || out_last)
                            $fatal(1,"ROM encoder mismatch frame=%0d word=%0d got=%h expected=%h",frame,word_index,out_word,expected[word_index]);
                    end else if(word_index!=138 || out_word!==0 || out_keep!==16'h0001 || !out_last)
                        $fatal(1,"ROM encoder tail mismatch");
                    word_index++;
                end
                tick++;
            end
            if(!done || word_index!=139) $fatal(1,"ROM encoder frame incomplete");
            out_ready=0;
            if(clocks-first>max_clocks) max_clocks=clocks-first;
        end
        $display("ROM ENCODER: 100 C frames PASSED; max test clocks=%0d",max_clocks);
        $finish;
    end
endmodule
