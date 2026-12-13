// 作用：在真实 KEM 控制和 XOF 握手下测量给定 Y、X 尝试次数的内部提交与外部发布周期。
// 迭代：AT10 单时钟诊断，只替换采样器数据，构造的字节流不作为真实种子 KAT。
`timescale 1ns/1ps
module tb_keygen_budget;
    bit clk, rst_n, start;
    always #5 clk = ~clk;
    wire busy, done;
    hqc_kem_top dut (
        .clk, .rst_n, .start, .mode(2'd0), .seed(256'd0), .seed_ek_in(256'd0),
        .m_in(128'd0), .salt_in(128'd0), .seed_dk_in(256'd0), .sigma_in(128'd0),
        .key_data(64'd0), .key_valid(1'b0), .key_last(1'b0), .key_ready(),
        .ct_data(64'd0), .ct_valid(1'b0), .ct_last(1'b0), .ct_ready(),
        .rd_vec(2'd0), .rd_addr(10'd0), .rd_data(), .rd_valid(), .seed_ek(),
        .seed_dk(), .k_out(), .busy, .done
    );
    `define SEQ dut.u_fast_core.u_seq
    int attempts, x_attempts, y_words, x_words;
    wire y = `SEQ.state_q == 7'd2;
    wire x = `SEQ.state_q == 7'd4;
    function automatic logic [63:0] stream(input int word_index, input int total);
        int offset, value;
        for (int i=0; i<8; i++) begin
            offset = word_index*8+i;
            value = offset/3 > total-67 ? offset/3 - (total-67) : 0;
            stream[8*i+:8] = value >> (8*(offset%3));
        end
    endfunction
    wire [63:0] sample_data = y ? stream(y_words, attempts) : stream(x_words, x_attempts);
    always @(posedge clk) begin
        if (!rst_n || start) begin y_words <= 0; x_words <= 0; end
        else if (`SEQ.samp_rand_valid && `SEQ.samp_rand_ready) begin
            if (y) y_words <= y_words+1;
            if (x) x_words <= x_words+1;
        end
    end
    always @(negedge clk) begin
        if (y || x) force `SEQ.samp_rand_data = sample_data;
        else release `SEQ.samp_rand_data;
    end
    task automatic measure(input int y_attempts, input int x_trials=67);
        int cycle, commit, x_start;
        attempts = y_attempts;
        x_attempts = x_trials;
        rst_n = 0;
        repeat (4) @(negedge clk);
        rst_n = 1;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        if (!busy) $fatal(1,"KeyGen not accepted");
        cycle = 0; commit = -1; x_start = -1;
        while (!done && cycle < `SEQ.KG_RELEASE_CLOCKS + 10000) begin
            if (x && x_start < 0) x_start = cycle;
            if (`SEQ.state_q == 7'd17 && !`SEQ.host_write_pending && commit < 0) commit = cycle;
            @(negedge clk);
            cycle++;
        end
        if (!done || x_start < 0 || `SEQ.y_rand_bytes_used_q != 3*attempts ||
            `SEQ.x_rand_bytes_used_q != 3*x_trials) $fatal(1,"invalid probe y=%0d x=%0d", attempts,x_trials);
        if (commit < 0 && `SEQ.state_q == 7'd17 && !`SEQ.host_write_pending) commit = cycle;
        $display("BUDGET y_attempts=%0d x_attempts=%0d x_start=%0d commit=%0d release=%0d", attempts,x_trials,x_start,commit,cycle);
    endtask
    initial begin
        if ($test$plusargs("combined_budget")) begin
            measure(67,140); measure(140,67); measure(103,104);
            measure(140,140); measure(202,202); measure(67,300);
        end else begin
            measure(67); measure(90); measure(91); measure(100);
            measure(125); measure(140); measure(202); measure(300);
        end
        $finish;
    end
    `undef SEQ
endmodule
