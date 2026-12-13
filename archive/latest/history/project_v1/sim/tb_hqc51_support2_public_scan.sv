`timescale 1ns/1ps
module tb_hqc51_support2_public_scan #(parameter bit FAST_READ=0, STREAM_RETIRE=0, SINGLE_PREFETCH=0);
    localparam int W=76, N=17669, RETIRE_II=STREAM_RETIRE ? 1 : (FAST_READ ? 2 : 3);
    localparam int FIRST_RETIRE=W+(FAST_READ ? 5 : 6);
    localparam int FIXED_CYCLES=FIRST_RETIRE+RETIRE_II*(W-1);
    logic clk=0, rst_n=0, start=0, rand_valid=0;
    logic [31:0] rand_word;
    wire rand_ready, busy, done, idx_valid;
    wire [6:0] idx_addr;
    wire [14:0] idx_data;
    int cycle, launch, received, emitted, max_cycles, input_gaps, data_differences;
    logic [31:0] words[0:W-1];
    logic [14:0] expected[0:W-1];
    logic [7:0] raw[0:911], indices[0:151];
    string vectors, base, suffix;
    hqc_support2_public_scan #(.FAST_READ(FAST_READ),.STREAM_RETIRE(STREAM_RETIRE),
        .SINGLE_PREFETCH(SINGLE_PREFETCH)) dut(.*);
    wire twin_ready,twin_busy,twin_done,twin_valid;
    wire [6:0] twin_addr;
    wire [14:0] twin_data;
    hqc_support2_public_scan #(.FAST_READ(FAST_READ),.STREAM_RETIRE(STREAM_RETIRE),
        .SINGLE_PREFETCH(SINGLE_PREFETCH)) twin(
        .clk,.rst_n,.start,.rand_valid,.rand_word(rand_word^32'h8314cb57),
        .rand_ready(twin_ready),.busy(twin_busy),.done(twin_done),.idx_valid(twin_valid),
        .idx_addr(twin_addr),.idx_data(twin_data));
    always #4 clk=~clk;

    always @(posedge clk) if (rst_n) begin
        cycle++;
        if ({twin_ready,twin_busy,twin_done,twin_valid,twin_addr,twin.state_q,twin.issued_q,
             twin.stored_q,twin.prefetch_cursor_q} !==
            {rand_ready,busy,done,idx_valid,idx_addr,dut.state_q,dut.issued_q,
             dut.stored_q,dut.prefetch_cursor_q})
            $fatal(1,"Support2 control/address trace depended on candidate data");
        if (start && !busy) begin
            launch=cycle; received=0; emitted=0;
        end
        if (rand_valid && rand_ready) received++;
        if (idx_valid) begin
            if (emitted>=W || idx_addr!==7'(W-1-emitted) || idx_data!==expected[idx_addr])
                $fatal(1,"Support2 result mismatch fixture=%s addr=%0d exp=%h got=%h",base,idx_addr,expected[idx_addr],idx_data);
            if (cycle-launch != FIRST_RETIRE+RETIRE_II*emitted+input_gaps)
                $fatal(1,"Support2 output cadence changed idx=%0d cycle=%0d",idx_addr,cycle-launch);
            if (twin_data!=idx_data) data_differences++;
            emitted++;
        end
    end
    task automatic run_job(input bit gapped=0);
        input_gaps=gapped ? 7 : 0;
        start=1;
        @(negedge clk);
        start=0;
        for (int i=0;i<W;i++) begin
            if (gapped && (i==5 || i==70)) begin
                rand_valid=0;
                repeat(i==5 ? 3 : 4) @(negedge clk);
            end
            if (!rand_ready) $fatal(1,"Continuous random input was stalled");
            rand_word=words[i]; rand_valid=1;
            @(negedge clk);
        end
        rand_valid=0;
        while (!done) @(negedge clk);
        if (cycle-launch!=FIXED_CYCLES+input_gaps || received!=W || emitted!=W)
            $fatal(1,"Support2 transaction edge/count mismatch: cycle=%0d",cycle-launch);
        if (!gapped) max_cycles=cycle-launch;
        @(negedge clk);
    endtask
    // Inverse map for directed target coefficients, not used for C vectors.
    function automatic logic [31:0] random_for(input int slot, target);
        logic [63:0] numerator, span;
        numerator=64'(target-slot)<<32;
        span=64'(N-slot);
        return 32'((numerator+span-1)/span);
    endfunction
    initial begin
        if (!$value$plusargs("vectors=%s",vectors)) $fatal(1,"Missing pinned vectors");
        repeat(4) @(negedge clk);
        rst_n=1;
        for (int c=0;c<100;c++) begin
            base=$sformatf("%s/case_%0d%0d%0d",vectors,c/100,c/10%10,c%10);
            foreach(raw[j]) raw[j]='x;
            $readmemh({base,"_support_stream.mem"},raw);
            foreach(raw[j]) if ($isunknown(raw[j])) $fatal(1,"Missing Support2 stream");
            for (int job=0;job<3;job++) begin
                suffix=job==0 ? "_r2.mem" : job==1 ? "_e.mem" : "_r1.mem";
                foreach(indices[j]) indices[j]='x;
                $readmemh({base,suffix},indices);
                foreach(indices[j]) if ($isunknown(indices[j])) $fatal(1,"Missing Support2 expected position");
                for (int j=0;j<W;j++) begin
                    int byte_addr;
                    byte_addr=4*(job*W+j);
                    words[j]={raw[byte_addr+3],raw[byte_addr+2],raw[byte_addr+1],raw[byte_addr]};
                    expected[j]=15'({indices[2*j+1],indices[2*j]});
                end
                run_job();
            end
        end
        for (int pattern=0;pattern<3;pattern++) begin
            base=$sformatf("directed_%0d",pattern);
            for (int j=0;j<W;j++) begin
                case(pattern)
                    0: words[j]=random_for(j,j);
                    1: words[j]=random_for(j,j==W-1 ? j : j+1);
                    default: words[j]=random_for(j,N-1);
                endcase
                expected[j]=pattern==2 && j==W-1 ? 15'(N-1) : 15'(j);
            end
            run_job();
        end
        run_job(1);
        // Abort with range results in flight, then reload a complete job.
        start=1;
        @(negedge clk);
        start=0;
        for (int j=0;j<13;j++) begin
            rand_word=words[j]; rand_valid=1;
            @(negedge clk);
        end
        rand_valid=0;
        rst_n=0;
        repeat(2) @(negedge clk);
        rst_n=1;
        repeat(5) begin
            @(negedge clk);
            if (busy || done || idx_valid) $fatal(1,"Aborted Support2 produced an output");
        end
        run_job();
        if (data_differences==0) $fatal(1,"Support2 twin stimulus did not vary the output data");
        $display("HQC51 PUBLIC SUPPORT2 TRACE PASS: different data, matched address/control and gapped cadence");
        $display("HQC51 PUBLIC SUPPORT2 PASS: 300 pinned + 3 directed sets, cycles=%0d",max_cycles);
        $finish;
    end
    initial begin #10000000; $fatal(1,"Support2 test timed out"); end
endmodule
