`timescale 1ns/1ps
module tb_quotient_schedule_factored;
    logic clk=0;
    always #4 clk=~clk;
    logic [9:0] address;
    wire [31:0] reference_word, factored_word;
    hqc_recovery_schedule u_reference (
        .clk,.num_address(7'd0),.rem_address(6'd0),.quot_address(address),
        .num_word(),.rem_word(),.quot_word(reference_word)
    );
    hqc_quotient_schedule_factored u_candidate (
        .clk,.address,.word_out(factored_word)
    );
    initial begin
        // An odd multiplier modulo 1024 visits every input with nonsequential
        // transitions. Check output retention and one rising-edge latency.
        for (int i=0; i<1024; i++) begin
            logic [31:0] previous;
            @(negedge clk);
            previous=factored_word;
            address=10'(i*137);
            #1;
            assert(factored_word===previous) else $fatal(1,"Schedule changed between edges");
            @(posedge clk);
            #1;
            assert(factored_word===reference_word && !$isunknown(factored_word))
                else $fatal(1,"Address %0d: expected %h got %h",address,reference_word,factored_word);
        end
        $display("QUOTIENT SCHEDULE: 1024/1024 MATCH");
        $finish;
    end
endmodule
