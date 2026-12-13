// 作用：以两个独立 SHAKE256 参考流逐字检查共享置换的交换和恢复。
// 迭代：20k LUT 顺序调度另查公开向量完成后才交付秘密字。
// 迭代：持续请求秘密流，覆盖公开流暂停、重启、环尾掩码及消费停顿。
`timescale 1ns/1ps
module tb_join_refill;
    bit clk, rst_n, start, stop, ready;
    always #5 clk = ~clk;
    wire valid, h_we;
    wire [63:0] secret_data;
    wire [7:0] h_addr;
    wire [127:0] h_data;
    logic [63:0] secret_ref[0:203];
    logic [127:0] public_ref[0:138];
    integer cycle, words, rows, swaps;
    hqc_sponge_fast dut (
        .clk, .rst_n, .join_start(start), .secret_refill_request(1'b1),
        .secret_seed(256'h1f1e1d1c1b1a191817161514131211100f0e0d0c0b0a09080706050403020100),
        .public_seed(256'h3f3e3d3c3b3a393837363534333231302f2e2d2c2b2a29282726252423222120),
        .join_h_we(h_we), .join_h_addr(h_addr), .join_h_data(h_data),
        .start(1'b0), .domain(3'd4), .msg_len_bytes(16'd0), .sq_len_bytes(16'd0),
        .sq_continuous(1'b1), .sq_stop(stop), .msg_data(64'd0), .msg_keep(8'd0),
        .msg_valid(1'b0), .msg_last(1'b0), .msg_ready(), .sq_data(secret_data),
        .sq_valid(valid), .sq_data_hi(), .sq_two(), .sq_ready(ready), .busy(), .done()
    );
    initial begin
        $readmemh("secret_ref.mem",secret_ref);
        $readmemh("public_ref.mem",public_ref);
        cycle=0; words=0; rows=0; swaps=0;
        `ifdef PUBLIC_FIRST
        wait(glbl.GSR === 1'b0);
        `endif
        repeat(4) @(negedge clk);
        rst_n=1; start=1;
        @(negedge clk); start=0;
        while ((words<204 || rows<139) && cycle<20000) begin
            ready = words<204 && cycle%7!=0;
            @(posedge clk);
            if (valid && ready) begin
                if (secret_data !== secret_ref[words]) $fatal(1,"secret mismatch at %0d",words);
                words++;
            end
            if (h_we) begin
                if (h_addr !== rows[7:0] || h_data !== public_ref[rows])
                    $fatal(1,"public mismatch at %0d",rows);
                rows++;
            end
            `ifdef PUBLIC_FIRST
            if(valid && rows<139) $fatal(1,"secret output before public polynomial completion");
            `else
            if (dut.joiner.phase==9) swaps++;
            `endif
            @(negedge clk);
            cycle++;
        end
        `ifndef PUBLIC_FIRST
        if(swaps<2) $fatal(1,"missing stream swaps");
        `endif
        if(words!=204 || rows!=139) $fatal(1,"incomplete join");
        $display("JOIN PASS secret=%0d public=%0d refills=%0d",words,rows,swaps);
        stop=1;
        @(negedge clk); $finish;
    end
endmodule
