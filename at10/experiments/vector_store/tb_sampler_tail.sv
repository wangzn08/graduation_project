// 作用：验证 Support1 在最后一个位置连续拒绝时的索引和消耗字节数。
// 迭代：AT10 末位置预取实验，覆盖阈值、取模重复、跨字拼接及输入停顿。
module tb_sampler_tail;
    bit clk;
    always #5 clk = ~clk;
    bit rst_n, start, valid;
    wire ready, done, idx_valid;
    wire [6:0] idx_addr;
    wire [14:0] idx_data;
    wire [15:0] bytes_used;
    logic [63:0] word_in;
    int rejects, sent, accepted, elapsed;

    function automatic logic [23:0] candidate(input int index);
        if (index < 66) return 128 + index;
        if (index >= 66 + rejects) return 24'd1023;
        case ((index - 66) % 3)
            0: return 24'd16767881;
            1: return 24'd17797; // 17669 + 128，命中第一个位置
            default: return 24'd193; // 命中倒数第二个位置
        endcase
    endfunction

    always_comb begin
        for (int i = 0; i < 8; i++)
            word_in[8*i +: 8] = candidate((sent*8+i)/3) >> (8*((sent*8+i)%3));
    end
    hqc_sampler_fast dut (
        .clk, .rst_n, .start, .stype(1'b0), .weight(7'd67),
        .rand_data(word_in), .rand_valid(valid), .rand_last(1'b0), .rand_ready(ready),
        .idx_re(4'b0), .idx_raddr_flat(28'b0), .idx_rdata_flat(), .idx_rvalid(),
        .rand_bytes_used(bytes_used), .busy(), .final_idx_valid(idx_valid),
        .support1_flush_committed(), .final_idx_addr(idx_addr), .final_idx_data(idx_data),
        .dense_re(1'b0), .dense_addr(8'b0), .dense_data(), .dense_valid(), .done
    );

    task automatic run_case(input int tail_rejects, input int stall_period);
        rejects = tail_rejects;
        sent = 0; accepted = 0; elapsed = 0;
        start = 1; valid = 0;
        @(negedge clk);
        start = 0;
        while (!done && elapsed < 5000) begin
            valid = elapsed % stall_period != 0;
            @(posedge clk);
            if (idx_valid) begin
                if (idx_addr !== accepted[6:0] ||
                    idx_data !== (accepted < 66 ? 128 + accepted : 1023))
                    $fatal(1, "index %0d addr=%0d value=%0d", accepted, idx_addr, idx_data);
                accepted++;
            end
            if (valid && ready) sent <= sent + 1;
            @(negedge clk);
            elapsed++;
        end
        if (!done || accepted != 67 || bytes_used !== 3*(67+rejects))
            $fatal(1, "rejects=%0d accepted=%0d bytes=%0d", rejects, accepted, bytes_used);
        $display("TAIL PASS rejects=%0d cycles=%0d bytes=%0d", rejects, elapsed, bytes_used);
        valid = 0;
        @(negedge clk);
    endtask

    initial begin
        repeat (3) @(negedge clk);
        rst_n = 1;
        run_case(0, 5);
        run_case(1, 7);
        run_case(9, 3);
        run_case(50, 11);
        $finish;
    end
endmodule
