`timescale 1ns/1ps
module tb_hqc51_dense_support_public #(parameter bit COMPOSE=0, RETAINED=0);
    localparam int FIRST=RETAINED ? 160 : (COMPOSE ? 159 : 78);
    logic clk=0,rst_n=0,start=0,drive_valid=0,rand_valid=0;
    logic [14:0] drive_data;
    logic [31:0] rand_word;
    wire index_valid,twin_valid,rand_ready;
    wire [14:0] index_data,twin_data;
    wire sampler_done,twin_sampler_done;
    wire [1139:0] retained_slots, twin_slots;
    wire [75:0] retained_repairs,twin_repairs;
    wire index_ready,busy,word_valid,done;
    wire [9:0] word_addr;
    wire [31:0] word_data;
    wire alt_ready,alt_busy,alt_valid,alt_done;
    wire [9:0] alt_addr;
    wire [31:0] alt_word;
    logic [7:0] indices[0:151],raw[0:911];
    logic [139*128-1:0] want;
    int count,cycle,start_edge,observed,packed_count;
    wire packed_valid;
    wire [7:0] packed_addr;
    wire [127:0] packed_data;
    bit compared_different;
    string vectors,base;
    hqc51_dense_support_public #(.RETAINED(RETAINED)) dut(
        .clk,.rst_n,.start(RETAINED ? sampler_done : start),.index_valid,.index_data,.retained_slots,.retained_repairs,
        .index_ready,.busy,.word_valid,.done,.word_addr,.word_data);
    hqc51_dense_support_pack128 packer(.*);
    hqc51_dense_support_public #(.RETAINED(RETAINED)) twin(
        .clk,.rst_n,.start(RETAINED ? twin_sampler_done : start),
        .index_valid(twin_valid),.index_data(twin_data),.retained_slots(twin_slots),.retained_repairs(twin_repairs),
        .index_ready(alt_ready),.busy(alt_busy),.word_valid(alt_valid),.done(alt_done),
        .word_addr(alt_addr),.word_data(alt_word));
    if (COMPOSE) begin : g_sampling
        wire twin_rand_ready;
        wire [6:0] idx_addr,twin_idx_addr;
        hqc_support2_public_scan #(.STREAM_RETIRE(1),.SINGLE_PREFETCH(1)) a(
            .clk,.rst_n,.start,.rand_word,.rand_valid,.rand_ready,.busy(),.done(sampler_done),
            .idx_valid(index_valid),.idx_addr,.idx_data(index_data)
`ifdef HQC_SUPPORT2_RETAIN_SLOTS
            ,.retained_slots,.retained_repairs
`endif
        );
        hqc_support2_public_scan #(.STREAM_RETIRE(1),.SINGLE_PREFETCH(1)) b(
            .clk,.rst_n,.start,.rand_word(rand_word^32'h8314cb57),.rand_valid,
            .rand_ready(twin_rand_ready),.busy(),.done(twin_sampler_done),
            .idx_valid(twin_valid),.idx_addr(twin_idx_addr),.idx_data(twin_data)
`ifdef HQC_SUPPORT2_RETAIN_SLOTS
            ,.retained_slots(twin_slots),.retained_repairs(twin_repairs)
`endif
        );
        always @(posedge clk) if (rst_n)
            if (rand_ready!==twin_rand_ready || index_valid!==twin_valid ||
                (index_valid && (idx_addr!==twin_idx_addr || (!RETAINED && (!index_ready || !alt_ready)))))
                $fatal(1,"Support2-to-dense handoff changed");
    end else begin : g_direct
        assign rand_ready=0;
        assign index_valid=drive_valid;
        assign twin_valid=drive_valid;
        assign index_data=drive_data;
        assign twin_data=15'd17668-drive_data;
        assign sampler_done=0;
        assign twin_sampler_done=0;
    end
`ifndef HQC_SUPPORT2_RETAIN_SLOTS
    assign retained_slots='0;
    assign twin_slots='0;
    assign retained_repairs='0;
    assign twin_repairs='0;
`endif
    always #4 clk=~clk;
    always @(posedge clk) if (rst_n) begin
        cycle++;
        if (start) begin start_edge=cycle; observed=0; packed_count=0; end
        if ({alt_ready,alt_busy,alt_valid,alt_done,twin.load_q,twin.row_q} !==
            {index_ready,busy,word_valid,done,dut.load_q,dut.row_q})
            $fatal(1,"Dense scan control changed with positions");
        #1;
        if (word_valid) begin
            if (alt_addr!==word_addr || word_addr!==10'(observed) ||
                word_data!==want[32*observed+:32] || done!==(observed==552))
                $fatal(1,"Dense Support2 mismatch at output word %0d",observed);
            if (cycle-start_edge!=FIRST+observed)
                $fatal(1,"Dense Support2 output cadence changed");
            if (word_data!=alt_word) compared_different=1;
            observed++;
        end
        if (packed_valid) begin
            if (packed_count>=139 || packed_addr!==8'(packed_count) ||
                packed_data!==want[128*packed_count+:128] ||
                cycle-start_edge!=FIRST+((packed_count==138) ? 553 : 4*(packed_count+1)))
                $fatal(1,"Packed support address/data/phase mismatch");
            packed_count++;
        end
    end
    initial begin
        if (!$value$plusargs("vectors=%s",vectors)) $fatal(1,"Missing pinned vectors");
        repeat(4) @(negedge clk);
        rst_n=1;
        for (int i=0;i<100;i++) for (int support=0;support<2;support++) begin
            base=$sformatf("%s/case_0%0d%0d",vectors,i/10,i%10);
            if (COMPOSE) begin
                foreach(raw[j]) raw[j]='x;
                $readmemh({base,"_support_stream.mem"},raw);
                foreach(raw[j]) if ($isunknown(raw[j])) $fatal(1,"Missing Support2 stream");
            end
            base={base,support==0 ? "_e.mem" : "_r1.mem"};
            foreach(indices[j]) indices[j]='x;
            $readmemh(base,indices);
            want=0;
            for (int j=0;j<76;j++) begin
                if ($isunknown({indices[2*j+1],indices[2*j]})) $fatal(1,"Missing position");
                want[{indices[2*j+1],indices[2*j]}]=1;
            end
            start=1;
            @(negedge clk);
            start=0;
            if (COMPOSE) begin
                for (int j=0;j<76;j++) begin
                    int offset;
                    offset=4*((support+1)*76+j);
                    if (!rand_ready) $fatal(1,"Support2 stopped accepting");
                    rand_word={raw[offset+3],raw[offset+2],raw[offset+1],raw[offset]};
                    rand_valid=1;
                    @(negedge clk);
                end
                rand_valid=0;
            end else begin
                for (int j=75;j>=0;j--) begin
                    if (!index_ready) $fatal(1,"Dense Support2 stopped accepting");
                    drive_data=15'({indices[2*j+1],indices[2*j]});
                    drive_valid=1;
                    @(negedge clk);
                end
                drive_valid=0;
            end
            while (!done) @(negedge clk);
            if (observed!=553) $fatal(1,"Dense Support2 truncated its output");
            count++;
            @(negedge clk);
            if (packed_count!=139) $fatal(1,"Missing packed support tail");
        end
        if (!compared_different) $fatal(1,"Dense twin test did not vary outputs");
        $display("HQC51 PUBLIC DENSE SUPPORT PASS: %0d sets, 553 words, cycles=%0d",count,FIRST+552);
        $finish;
    end
    initial begin #5000000; $fatal(1,"Dense support test timeout"); end
endmodule
