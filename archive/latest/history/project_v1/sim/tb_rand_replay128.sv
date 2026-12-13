`timescale 1ns/1ps
module tb_rand_replay128;
    localparam int WORDS=113, ROWS=57, PREFIX=38;
    logic clk=0, rst_n=0, capture_start=0, capture_valid=0;
    logic replay_enable=0, replay_ready=0, bypass_prefix=0;
    logic mem_issue_ready=0;
    logic [63:0] capture_data;
    wire capture_ready, capture_done, replay_valid, mem_we, mem_re;
    wire [63:0] replay_data;
    wire [5:0] mem_addr;
    wire [127:0] mem_wdata;
    logic [2:0] rd_valid=0;
    logic [127:0] mem[0:ROWS-1], rd_data[0:2];
    int writes, reads, seed;
    always #4 clk=~clk;
    hqc_rand_replay128 #(.RAW_WORDS(WORDS),.BYPASS_WORDS(PREFIX)) dut(
        .clk,.rst_n,.capture_start,.bypass_prefix,.capture_data,.capture_valid,
        .capture_ready,.capture_done,.replay_enable,.replay_data,.replay_valid,
        .replay_ready,.mem_issue_ready,.mem_we,.mem_re,.mem_addr,.mem_wdata,
        .mem_rvalid(rd_valid[2]),.mem_rdata(rd_data[2])
    );
    always @(posedge clk) begin
        if (!rst_n) rd_valid<=0;
        else rd_valid<={rd_valid[1:0],mem_re};
        if (mem_we) begin
            assert(mem_addr==writes) else $fatal(1,"Capture row order");
            mem[mem_addr]<=mem_wdata;
            writes++;
        end
        if (mem_re) begin
            assert(mem_addr==reads) else $fatal(1,"Replay row order");
            rd_data[0]<=mem[mem_addr];
            reads++;
        end
        rd_data[1]<=rd_data[0];
        rd_data[2]<=rd_data[1];
    end
    always @(negedge clk)
        mem_issue_ready <= !mem_issue_ready;
    function automatic logic [63:0] sample(input int n, run);
        return {32'(n*29+run),32'(n*7-run)};
    endfunction
    initial begin
        repeat (3) @(negedge clk);
        rst_n=1;
        for (int run=0;run<8;run++) begin
            int produced, consumed, steps, first_row;
            bypass_prefix=run[0];
            consumed=bypass_prefix ? PREFIX : 0;
            first_row=consumed/2;
            writes=first_row; reads=first_row; produced=0; steps=0;
            capture_start=1;
            @(negedge clk);
            capture_start=0;
            while (produced<WORDS) begin
                capture_valid=((produced+steps+run)%5 != 2);
                capture_data=sample(produced,run);
                @(posedge clk);
                if (capture_valid && capture_ready) produced++;
                @(negedge clk);
                steps++;
            end
            capture_valid=0;
            assert(capture_done && writes==ROWS) else $fatal(1,"Wrong capture boundary");
            assert(mem[ROWS-1][127:64]==0) else $fatal(1,"Last word padding");
            while (consumed<WORDS) begin
                replay_enable=((steps+run)%11 != 3);
                replay_ready=((2*steps+run)%7 != 1);
                @(posedge clk);
                if (replay_valid && replay_ready) begin
                    assert(replay_data===sample(consumed,run))
                        else $fatal(1,"Data order run=%0d index=%0d",run,consumed);
                    consumed++;
                end
                @(negedge clk);
                steps++;
            end
            replay_enable=0;
            replay_ready=0;
            assert(reads==ROWS) else $fatal(1,"Wrong replay row count");
        end
        $display("RANDOM REPLAY: 8 x 113 WORDS PASS (4 prefix bypass)");
        $finish;
    end
    initial #80000 $fatal(1,"Replay watchdog");
endmodule
