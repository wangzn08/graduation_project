// 作用：逐项核对 Welch–Berlekamp 插值步的公开服务周期与主元更新。
// 迭代：AT10 覆盖 30 个步号、所有行次数分配，以及两项偏差的四种零模式。
`timescale 1ns/1ps
module tb_wb_service;
    bit clk, rst_n, init, valid, peek;
    always #5 clk = ~clk;
    wire ready, busy, done, peek_done;
    wire [5:0] idx;
    logic [1:0] discrepancies;
    logic [31:0] products;
    hqc_wb_basis_scheduled #(.EXTERNAL_ARITH(1), .SYNC_ANCHOR(1)) dut(
        .clk, .rst_n, .init, .step_valid(valid), .step_ready(ready), .step_done(done),
        .busy, .step_index(idx), .peek_valid(peek), .peek_done, .peek_addr(5'd0),
        .point(8'd0), .next_point(8'd0), .symbol_in(8'd0), .anchor_value(8'd0),
        .inverse_weight(8'd0), .inverse_anchor(8'd0), .shared_inverse_value(8'd0),
        .shared_mul_product(products));

    // 在实际外部乘法接口提供包含指定偏差的返回值，所有时序状态与计数器均由 DUT 生成。
    always_comb begin
        products = 0;
        if (dut.state == 2) begin
            products[7:0] = dut.cache_q[0] ^ (discrepancies[0] ? 8'hac : 8'd0);
            products[15:8] = dut.cache_q[2] ^ (discrepancies[1] ? 8'h53 : 8'd0);
        end
    end
    task automatic step(input int i, input logic [1:0] pattern);
        if (ready !== 1 || idx !== i[5:0]) $fatal(1,"step precondition i=%0d",i);
        discrepancies=pattern;
        valid=1;
        @(negedge clk);
        valid=0;
        for (int age=0;age<=i+8;age++) begin
            if (busy !== 1 || done !== 0 || ready !== 0 || idx !== i[5:0])
                $fatal(1,"premature change i=%0d age=%0d",i,age);
            @(negedge clk);
        end
        if (busy !== 0 || done !== 1 || idx !== i+1 || ready !== (i<29))
            $fatal(1,"service edge mismatch i=%0d",i);
    endtask

    int cases_checked=0;
    initial begin
        repeat(3) @(negedge clk);
        rst_n=1;
        for (int i=0;i<30;i++)
            for (int d0=0;d0<=i;d0++)
                for (int mask=0;mask<4;mask++) begin
                    init=1;
                    @(negedge clk);
                    init=0;
                    // 每一步只使预选行偏差非零，从初始化抵达指定的行次数分配。
                    #1;
                    for (int j=0;j<i;j++) step(j,j<d0 ? 2'b01 : 2'b10);
                    if (dut.bound[0] !== d0 || dut.bound[1] !== i-d0)
                        $fatal(1,"wrong reachable rank split i=%0d d0=%0d",i,d0);
                    step(i,mask[1:0]);
                    peek=1;
                    @(negedge clk);
                    if (peek_done !== 1 || done !== 0 || ready !== 0)
                        $fatal(1,"peek handshake mismatch");
                    peek=0;
                    cases_checked++;
                end
        $display("WB SERVICE PASS classes=%0d steps=30 edge=index+9",cases_checked);
        $finish;
    end
endmodule
