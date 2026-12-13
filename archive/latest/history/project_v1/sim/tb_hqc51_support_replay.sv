`timescale 1ns/1ps
module tb_hqc51_support_replay;
    import hqc_kem_pkg::*;
    logic clk = 0, rst_n = 0;
    always #4 clk = ~clk;
    logic capture_start = 0, capture_valid = 0, sample_start = 0;
    logic [63:0] capture_data;
    wire capture_ready, capture_done, mem_we, mem_re, replay_valid, replay_ready;
    wire busy, done, final_idx_valid;
    wire [63:0] replay_data;
    wire [5:0] mem_addr;
    wire [127:0] mem_wdata;
    logic mem_rvalid = 0;
    logic [127:0] mem_rdata, mem[0:56];
    wire [6:0] final_idx_addr;
    wire [14:0] final_idx_data;
    wire [15:0] rand_bytes_used;
`ifdef HQC_DENSE_SUPPORT
    logic dense_re = 0;
    logic [7:0] dense_addr;
    wire [127:0] dense_data;
    wire dense_valid;
`endif
    hqc_rand_replay128 #(.RAW_WORDS(114)) replay (
        .clk, .rst_n, .capture_start, .bypass_prefix(1'b0), .capture_data, .capture_valid, .capture_ready,
        .capture_done, .replay_enable(busy), .replay_data, .replay_valid, .replay_ready,
        .mem_issue_ready(1'b1), .mem_we, .mem_re, .mem_addr, .mem_wdata, .mem_rvalid, .mem_rdata
    );
    always @(posedge clk) begin
        mem_rvalid <= rst_n && mem_re;
        if (mem_re) mem_rdata <= mem[mem_addr];
        if (mem_we) mem[mem_addr] <= mem_wdata;
    end
    hqc_sampler_fast #(.MAX_W(76), .BITMAP(1), .SINGLE_INDEX_SCAN(1), .RANGE_PIPELINE(1)) sampler (
        .clk, .rst_n, .start(sample_start), .stype(S_SUPPORT2), .weight(7'd76),
        .rand_data(replay_data), .rand_valid(replay_valid), .rand_last(1'b0), .rand_ready(replay_ready),
        .idx_re('0), .idx_raddr_flat('0), .idx_rdata_flat(), .idx_rvalid(),
        .rand_bytes_used, .busy, .done, .final_idx_valid, .final_idx_addr, .final_idx_data
`ifdef HQC_DENSE_SUPPORT
        ,.dense_re,.dense_addr,.dense_data,.dense_valid
`endif
    );

    logic [7:0] raw[0:911], expected[0:151];
    bit [75:0] seen;
    int words = 0, minimum = 10000, maximum = 0;
`ifdef HQC_BITMAP_LOW_MASK
    int low_inserts, low_repairs, high_repairs;
    always @(posedge clk) if (rst_n) begin
        if (sampler.g_bitmap.low_insert) low_inserts++;
        if (sampler.g_bitmap.low_repair) begin
            if (sampler.bitmap_low) low_repairs++;
            else high_repairs++;
        end
    end
`endif
    string vectors;
    always @(posedge clk) if (rst_n) begin
        if (replay_valid && replay_ready) words = words + 1;
        if (final_idx_valid) begin
            if (final_idx_addr >= 76 || seen[final_idx_addr]) $fatal(1,"Bad Support2 index address");
            if ({1'b0,final_idx_data} !== {expected[2*final_idx_addr+1],expected[2*final_idx_addr]})
                $fatal(1,"Support2 index mismatch at address %0d",final_idx_addr);
            seen[final_idx_addr] = 1;
        end
    end
    initial begin
        if (!$value$plusargs("vectors=%s",vectors)) $fatal(1,"Missing vectors");
        repeat (4) @(negedge clk);
        rst_n = 1;
        for (int c=0;c<100;c++) begin
            string base;
            base = $sformatf("%s/case_%0d%0d%0d",vectors,c/100,c/10%10,c%10);
            foreach (raw[j]) raw[j] = 'x;
            $readmemh({base,"_support_stream.mem"},raw);
            foreach (raw[j]) if ($isunknown(raw[j])) $fatal(1,"Missing randomness");
            words = 0;
            capture_start = 1;
            @(negedge clk);
            capture_start = 0;
            for (int w=0; w<114; w++) begin
                if (!capture_ready) $fatal(1,"Replay capture stopped early");
                for (int b=0;b<8;b++) capture_data[8*b+:8] = raw[8*w+b];
                capture_valid = 1;
                @(negedge clk);
            end
            capture_valid = 0;
            if (!capture_done) $fatal(1,"Replay capture did not complete");
            for (int job=0;job<3;job++) begin
                int elapsed;
                string suffix;
`ifdef HQC_DENSE_SUPPORT
                bit [139*128-1:0] expected_bitmap;
`endif
                suffix = job==0 ? "_r2.mem" : job==1 ? "_e.mem" : "_r1.mem";
                foreach(expected[j]) expected[j] = 'x;
                $readmemh({base,suffix},expected);
                foreach(expected[j]) if ($isunknown(expected[j])) $fatal(1,"Missing support");
                seen = 0;
                sample_start = 1;
                @(negedge clk);
                sample_start = 0;
                elapsed = 0;
                while (!done && elapsed < 2048) begin @(negedge clk); elapsed++; end
                if (!done || rand_bytes_used != 304 || words != (job+1)*38 || seen != '1)
                    $fatal(1,"Support2 stream boundary failed: case=%0d job=%0d words=%0d indices=%0d",c,job,words,$countones(seen));
                if (elapsed < minimum) minimum = elapsed;
                if (elapsed > maximum) maximum = elapsed;
                @(negedge clk);
`ifdef HQC_DENSE_SUPPORT
                expected_bitmap = '0;
                for (int j=0; j<76; j++)
                    expected_bitmap[int'({expected[2*j+1],expected[2*j]})] = 1'b1;
                dense_re = 1;
                for (int row=0; row<139; row++) begin
                    dense_addr = 8'(row);
                    @(negedge clk);
                    if (!dense_valid || dense_data !== expected_bitmap[128*row+:128])
                        $fatal(1,"Support2 bitmap mismatch: case=%0d job=%0d row=%0d",c,job,row);
                end
                dense_re = 0;
`endif
            end
        end
`ifdef HQC_BITMAP_LOW_MASK
        if (low_inserts==0 || high_repairs==0)
            $fatal(1,"Missing low insert or high-to-low repair coverage");
        $display("BITMAP MASK COVERAGE: low insert=%0d low repair=%0d high repair=%0d",
                 low_inserts,low_repairs,high_repairs);
`endif
        $display("HQC51 SUPPORT REPLAY PASS: 300 sets, 22800 indices, cycles=%0d..%0d",minimum,maximum);
        $finish;
    end
    initial begin #8000000; $fatal(1,"Support replay timeout"); end
endmodule
