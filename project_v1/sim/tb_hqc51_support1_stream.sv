`timescale 1ns/1ps
module tb_hqc51_support1_stream;
    import hqc_kem_pkg::*;
    localparam int N=17669, WEIGHT=67, PREFIX=22016;
    localparam int ATTEMPTS=PREFIX+WEIGHT, WORDS=(3*ATTEMPTS+7)/8;
    logic clk=0, rst_n=0, start=0, rand_valid=0;
    logic [63:0] rand_data;
    wire rand_ready, done, idx_valid;
    wire [6:0] idx_addr;
    wire [14:0] idx_data;
    wire [15:0] bytes_used;
    int trial, attempts, indices, service, max_service, assembly, max_gap;
    int last_attempt, cycle;
    bit count_active;
    always #4 clk=~clk;

    function automatic int expected_index(input int index);
        if (index==0) return trial ? 1 : 129;
        return index[0] ? 2+index : 512+73*index;
    endfunction

    function automatic logic [23:0] candidate(input int index);
        if (index==0) return 24'(expected_index(0));
        if (index<=PREFIX)
            return index[0] ? 24'hffffff : 24'(expected_index(0)+N*(index%949));
        return 24'(expected_index(index-PREFIX)+N*(index%949));
    endfunction

    hqc_sampler_fast #(.MAX_W(76),.BITMAP(1),.SINGLE_INDEX_SCAN(1)) dut (
        .clk,.rst_n,.start,.stype(S_SUPPORT1),.weight(7'(WEIGHT)),
        .rand_data,.rand_valid,.rand_last(1'b0),.rand_ready,
        .idx_re('0),.idx_raddr_flat('0),.idx_rdata_flat(),.idx_rvalid(),
        .rand_bytes_used(bytes_used),.busy(),.done,
        .final_idx_valid(idx_valid),.final_idx_addr(idx_addr),.final_idx_data(idx_data)
    );

    always @(posedge clk) if (rst_n && count_active) begin
        cycle++;
        case (dut.state_q)
            dut.SA_S1_GET: if (dut.rand_word_valid_q) begin
                service++;
                assembly++;
                if (dut.candidate_complete) begin
                    if (attempts>=ATTEMPTS || dut.completed_candidate !== candidate(attempts))
                        $fatal(1,"Candidate differs at offset %0d",attempts);
                    if (attempts>0 && cycle-last_attempt>max_gap) max_gap=cycle-last_attempt;
                    last_attempt=cycle;
                    attempts++;
                end
            end
            dut.SA_S1_REDUCE, dut.SA_BM_QUERY, dut.SA_BM_COMMIT: service++;
            default: ;
        endcase
        if (service>max_service) max_service=service;
        if ((dut.state_q==dut.SA_S1_GET && dut.rand_word_valid_q &&
             dut.candidate_complete && dut.completed_candidate>=24'd16767881) ||
             dut.state_q==dut.SA_BM_COMMIT) begin
            if (service>7) $fatal(1,"Support1 candidate exceeded local service bound");
            service=0;
        end
        if (idx_valid) begin
            if (indices>=WEIGHT || idx_addr !== 7'(indices) ||
                idx_data !== 15'(expected_index(indices)))
                $fatal(1,"Support1 accepted the wrong index at slot %0d",indices);
            indices++;
        end
        if (done && (attempts!=ATTEMPTS || indices!=WEIGHT || bytes_used!==16'(3*ATTEMPTS)))
            $fatal(1,"Support1 terminated early or reported an incorrect byte count");
    end

    initial begin
        repeat (3) @(negedge clk);
        rst_n=1;
        for (trial=0;trial<2;trial++) begin
            attempts=0; indices=0; service=0; max_service=0;
            assembly=0; max_gap=0; cycle=0; last_attempt=0;
            count_active=1;
            start=1;
            @(negedge clk);
            start=0;
            for (int word=0;word<WORDS;word++) begin
                if (word%11==3) repeat (4) @(negedge clk);
                for (int b=0;b<8;b++) begin
                    logic [23:0] c;
                    int offset;
                    offset=8*word+b;
                    c=offset<3*ATTEMPTS ? candidate(offset/3) : 24'hffffff;
                    rand_data[8*b+:8]=c[8*(offset%3)+:8];
                end
                rand_valid=1;
                do @(posedge clk); while (!rand_ready);
                @(negedge clk);
                rand_valid=0;
            end
            wait(done);
            @(negedge clk);
            if (assembly != ATTEMPTS+(3*ATTEMPTS-1)/8-(3*ATTEMPTS-1)/24)
                $fatal(1,"Wordwise assembly schedule differs from its model");
            $display("SUPPORT1 STREAM trial=%0d attempts=%0d commits=%0d assembly=%0d max_local=%0d max_gap=%0d",
                     trial,attempts,indices,assembly,max_service,max_gap);
            // Let the posedge monitor observe done before starting the next job.
            repeat (2) @(negedge clk);
            count_active=0;
        end
        $display("HQC51 SUPPORT1 STREAM PASS");
        $finish;
    end
    initial #4000000 $fatal(1,"Support1 stream watchdog");
endmodule
