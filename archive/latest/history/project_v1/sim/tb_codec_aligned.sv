`timescale 1ns/1ps
module tb_codec_aligned #(parameter bit PIPELINED_DIVISION=1);
    localparam DIR="../../reports/wb_anchor_vectors";
    logic clk=0,rst_n=0,start=0,decode=0,in_valid=0,in_last=0,out_ready=0;
    logic [127:0] in_word;
    logic [15:0] in_keep;
    wire in_ready,out_valid,out_last,uncorrectable,busy,done;
    wire [127:0] out_word;
    wire [15:0] out_keep;
    logic [127:0] message[0:0],encoded[0:137],received[0:137];
    logic [127:0] bounded[0:99],raw_c[0:99];
    logic statuses[0:99];
    longint cycles=0;
    int max_encode=0,max_decode=0,rejects=0,payload_differences=0;
    always #5 clk=~clk;
    always @(posedge clk) cycles<=cycles+1;
`ifdef HQC_DECODE_ONLY_TEST
    longint first_word, last_word, first_valid;
    int max_from_first=0, max_from_last=0;
    int accepted_words=0;
    always @(posedge clk) begin
        if(!rst_n || start) begin
            accepted_words=0; first_word=-1; last_word=-1; first_valid=-1;
        end else begin
            if(in_valid && in_ready) begin
                if(accepted_words==0) first_word=cycles;
                accepted_words++;
                last_word=cycles;
            end
            if(out_valid && first_valid<0) first_valid=cycles;
        end
    end
    hqc_decode_only #(.MATRIX_FILE({DIR,"/anchor_matrix.mem"}),.METADATA_FILE({DIR,"/point_metadata.mem"}),
        .POLYNOMIAL_FILE({DIR,"/anchor_polynomial.mem"}),.OUTPUT_METADATA_FILE({DIR,"/output_metadata.mem"})) dut(.*);
`else
    hqc_codec_aligned #(.MATRIX_FILE({DIR,"/anchor_matrix.mem"}),.METADATA_FILE({DIR,"/point_metadata.mem"}),
        .GAO_MATRIX_FILE({DIR,"/gao_matrix.mem"}),.GAO_MODULUS_FILE({DIR,"/gao_modulus.mem"}),
        .POLYNOMIAL_FILE({DIR,"/anchor_polynomial.mem"}),.OUTPUT_METADATA_FILE({DIR,"/output_metadata.mem"}),
        .PIPELINED_DIVISION(PIPELINED_DIVISION)) dut(.*);
`endif
    task automatic load_case(input int frame);
        string prefix;
        begin
            prefix=$sformatf("../module_vectors/codec/case_%0d%0d%0d",frame/100,(frame/10)%10,frame%10);
`ifndef HQC_DECODE_ONLY_TEST
            $readmemh({prefix,"_message.mem"},message);
            $readmemh({prefix,"_codec_expected.mem"},encoded);
`endif
            $readmemh({prefix,"_codec_received.mem"},received);
        end
    endtask
    task automatic begin_frame(input bit mode);
        begin
            while(busy) @(negedge clk);
            @(negedge clk); decode=mode; start=1;
            @(negedge clk); start=0;
        end
    endtask
    task automatic send(input logic [127:0] value,input logic [15:0] keep,input bit last);
        begin
            @(negedge clk); in_word=value; in_keep=keep; in_last=last; in_valid=1;
            while(!in_ready) @(negedge clk);
            @(negedge clk); in_valid=0; in_last=0;
        end
    endtask
    task automatic receive(input logic [127:0] want,input logic [15:0] keep,input bit last,input int seed);
        bit holding;
        logic [127:0] held_word;
        logic [15:0] held_keep;
        logic held_last;
        int ticks;
        begin
            holding=0; ticks=0;
            while(ticks<5000) begin
                @(negedge clk); out_ready=(ticks+seed)%5!=2;
                if(holding && (!out_valid || out_word!==held_word || out_keep!==held_keep || out_last!==held_last))
                    $fatal(1,"codec output changed under backpressure");
                if(out_valid && !out_ready && !holding) begin
                    holding=1; held_word=out_word; held_keep=out_keep; held_last=out_last;
                end
                if(out_valid && out_ready) begin
                    if(out_word!==want || out_keep!==keep || out_last!==last)
                        $fatal(1,"codec mismatch got=%032h/%h/%b want=%032h/%h/%b",out_word,out_keep,out_last,want,keep,last);
                    @(posedge clk); @(negedge clk); out_ready=0;
                    return;
                end
                ticks++;
            end
            $fatal(1,"codec output timeout");
        end
    endtask
    task automatic abort_decode;
        begin
            load_case(0); begin_frame(1);
            for(int word=0;word<3;word++) send(received[word],16'hffff,0);
            repeat(4) @(negedge clk); rst_n=0; in_valid=0; out_ready=0;
            repeat(3) @(negedge clk); rst_n=1;
            repeat(2) @(negedge clk);
            if(busy || out_valid || done) $fatal(1,"codec reset recovery");
        end
    endtask
    initial begin
        $readmemh({DIR,"/codec_bounded_message.mem"},bounded);
        $readmemh({DIR,"/codec_bounded_status.mem"},statuses);
        $readmemh({DIR,"/codec_raw_c_message.mem"},raw_c);
        repeat(4) @(negedge clk); rst_n=1;
        abort_decode();
`ifndef HQC_DECODE_ONLY_TEST
        for(int frame=0;frame<100;frame++) begin
            longint first;
            load_case(frame); first=cycles; begin_frame(0);
            send(message[0],16'hffff,1);
            for(int word=0;word<138;word++) receive(encoded[word],16'hffff,0,frame+word);
            receive(0,16'h0001,1,frame+138);
            while(!done) @(negedge clk);
            if(cycles-first>max_encode) max_encode=int'(cycles-first);
            if(uncorrectable) $fatal(1,"encoder failure flag");
        end
`endif
        for(int frame=0;frame<100;frame++) begin
            longint first;
            load_case(frame); first=cycles; begin_frame(1);
            for(int word=0;word<138;word++) send(received[word],16'hffff,word==137);
            while(!out_valid && cycles-first<5000) @(negedge clk);
            if(!out_valid || uncorrectable!==statuses[frame]) $fatal(1,"codec status frame=%0d",frame);
            if(!statuses[frame] && bounded[frame]!==raw_c[frame]) $fatal(1,"valid C mismatch");
            rejects+=int'(statuses[frame]);
            payload_differences+=int'(bounded[frame]!==raw_c[frame]);
            receive(bounded[frame],16'hffff,1,frame);
            while(!done) @(negedge clk);
            if(cycles-first>max_decode) max_decode=int'(cycles-first);
`ifdef HQC_DECODE_ONLY_TEST
            if(accepted_words!=138 || first_word<0 || last_word<first_word || first_valid<last_word)
                $fatal(1,"invalid decode-only measurement boundary");
            if(first_valid-first_word>max_from_first) max_from_first=int'(first_valid-first_word);
            if(first_valid-last_word>max_from_last) max_from_last=int'(first_valid-last_word);
`endif
        end
`ifdef HQC_DECODE_ONLY_TEST
        $display("DECODE ONLY: 100 bounded decode cases PASSED");
        $display("DECODE ONLY MAX: bench_to_done=%0d first_input_to_valid=%0d last_input_to_valid=%0d",
                 max_decode,max_from_first,max_from_last);
`elsif HQC_GAO_CONTROL
        $display("CODEC GAO CONTROL: 100 encode / 100 bounded decode cases PASSED");
`else
        $display("CODEC ALIGNED EXPERIMENT: 100 encode / 100 bounded decode cases PASSED");
`endif
        $display("CODEC ONLINE MAX CYCLES: ENCODE=%0d DECODE=%0d",max_encode,max_decode);
        $display("CODEC CONTRACT AUDIT: bounded_rejects=%0d C_invalid_payload_differences=%0d",rejects,payload_differences);
`ifndef HQC_GAO_CONTROL
        if(PIPELINED_DIVISION && max_decode>1600) $fatal(1,"codec initial cycle gate failed");
`ifdef HQC_RANK_BUDGET
`ifdef HQC_DIRECT_RECOVERY
        if(max_decode>1300) $fatal(1,"codec combined Gao comparison cycle gate failed");
`else
        if(PIPELINED_DIVISION && max_decode>1300) $fatal(1,"codec rank-budget cycle gate failed");
`endif
`endif
`endif
        $finish;
    end
    initial begin #20000000; $fatal(1,"codec global timeout"); end
endmodule
