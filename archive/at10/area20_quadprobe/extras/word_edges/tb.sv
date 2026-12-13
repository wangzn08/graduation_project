// tb_mul_phase4.sv
// 作用：用同一组向量检查各乘法器的外部读接口、流式结果、常驻结果及周期。
// 迭代：采用当前 HQC-1 参数与独立环乘积参考值。
`ifndef EXPERIMENT_MUL
`define EXPERIMENT_MUL hqc_mul_phase4
`endif
module tb_mul_phase4;
    bit clk,rst_n,start,product_re,product_we;
    bit [7:0] write_addr;
    bit [127:0] write_data;
    always #4 clk=~clk;
`ifdef TEST_FOLD512
    bit clk_fast;
    always #2 clk_fast=~clk_fast;
`endif
    bit [6:0] weight;
    reg index_we=0;
    reg [6:0] index_address;
    reg [14:0] index_data;
    wire idx_re,done,we,busy,pv,preview;
    wire [47:0] rows;
    wire [7:0] requests,wa,pa;
    wire [127:0] wd,pd;
    reg [119:0] indices_word;
    reg [7:0] idx_valid;
    bit [7:0] product_addr;
    logic [127:0] operand[139],gold[139];
    logic [15:0] indices[80];
    reg [1023:0] data_pipe[3];
    reg [7:0] valid_pipe[3];
    int f,w,total,cycles,beats,streams,previews,seen[128];
`ifdef TEST_WRITE_WINDOWS
    bit cache_we;
    bit [7:0] cache_wa;
    bit [1:0] slot;
    bit [127:0] cache_word;
`ifdef TEST_INTERLEAVE
    bit [1:0] write_slot;
    wire ct_permit,key_permit;
    task automatic host_write(input bit [1:0] target,input int addr,input bit [127:0] data);
        @(negedge clk); cache_we=0;
        while((target==1 && !ct_permit)||(target==2 && !key_permit)) @(negedge clk);
        write_slot=target; cache_we=1; cache_wa=addr; cache_word=data;
    endtask
`endif
`endif
    `EXPERIMENT_MUL #(
`ifdef TEST_SERIAL
                    .SERIAL_RESULT(1),
`endif
`ifdef TEST_TRIPLE
                    .TRIPLE(1),
`endif
`ifdef TEST_NINE
                    .NINE_BANK(1),
`endif
`ifdef TEST_ONE_STORE
                    .ONE_STORE(1),
`endif
`ifdef TEST_NATIVE
                    .NATIVE_LOAD(1),
`endif
`ifdef TEST_SPLICE
                    .SPLICE(1),
`endif
`ifdef TEST_TWO_TAPS
                    .TAPS(2),
`endif
`ifdef TEST_COMPACT
                    .COMPACT(1),
`endif
`ifdef TEST_BURST
                    .DIRECT_RETIRE(1),
`endif
`ifdef TEST_GATHER_DIGIT
                    .DIGIT(`TEST_GATHER_DIGIT),
`endif
`ifdef TEST_CHUNK_BITS
                    .CHUNK_BITS(`TEST_CHUNK_BITS),
`endif
`ifdef TEST_FOLD512
                    .FOLD512(`TEST_FOLD512),
`endif
                    .W(512),.MAX_W(76),.WINDOW_MODE(1),.READ_AHEAD(2),
                    .RESIDENT_PRODUCT(1),.STREAM_RESULT_PORT(1)) dut(.consumer_ready(1'b1),.clk,.rst_n,.start,.weight,.index_we,.index_address,.index_data,
`ifdef TEST_FOLD512
        .clk_fast,
`endif
`ifdef TEST_WRITE_WINDOWS
        .window_we(cache_we),.window_wa(cache_wa),.window_rslot(slot),.window_wdata(cache_word),
`ifdef TEST_INTERLEAVE
        .window_wslot(write_slot),.window_ct_ready(ct_permit),.window_key_ready(key_permit),
`else
        .window_wslot(slot),
`endif
`endif
        .src_re(requests),.src_row(rows),.src_rdata(data_pipe[2]),
        .src_rvalid(valid_pipe[2]),.result_we(we),.result_waddr(wa),.result_wdata(wd),
        .result_preview_valid(preview),.result_preview_addr(pa),.stream_result(previews!=0 && !product_re),
        .product_re,.product_we,.product_raddr(product_addr),.product_waddr(write_addr),
        .product_wdata(write_data),.product_rvalid(pv),.product_rdata(pd),.busy,.done);
    always @(posedge clk) begin
        
        for(int b=0;b<8;b++) begin
            
            if(requests[b]) begin
                if(8*rows[(7-b)*6+:6]+b>=139) $fatal(1,"dense address");
                data_pipe[0]<={8{operand[8*rows[(7-b)*6+:6]+b]}};
            end
        end
        valid_pipe[0]<=requests;
        for(int d=1;d<3;d++) begin valid_pipe[d]<=valid_pipe[d-1]; data_pipe[d]<=data_pipe[d-1];end
    end
    initial begin
        f=$fopen("phase_products.txt","r"); if(!f) $fatal;
        repeat(4) @(negedge clk); rst_n=1;
        while($fscanf(f,"%d",w)==1) begin
            foreach(operand[j]) if($fscanf(f,"%h",operand[j])!=1) $fatal;
            for(int i=0;i<w;i++) if($fscanf(f,"%h",indices[i])!=1) $fatal;
            foreach(gold[j]) if($fscanf(f,"%h",gold[j])!=1) $fatal;
`ifdef EDGE_CASE_COUNT
            operand[138][127:5]='1;
            for(int loc=w-1;loc>=0;loc--) begin
                @(negedge clk); index_we=1; index_address=loc; index_data=indices[loc];
            end
            @(negedge clk); index_we=0;
            if(total==1) begin
                @(negedge clk); weight=w; start=1;
                @(negedge clk); start=0;
                repeat(32) @(negedge clk);
                rst_n=0; repeat(4) @(negedge clk); rst_n=1;
            end
`endif
`ifdef TEST_WRITE_WINDOWS
            slot=total%3;
`ifdef TEST_INTERLEAVE
            if(total<2) begin
                slot=total+1;
                foreach(operand[j]) begin
                    host_write(3-slot,j,~operand[j]);
                    host_write(slot,j,operand[j]);
                end
            end else begin
                write_slot=slot;
`endif
            foreach(operand[j]) begin
                @(negedge clk); cache_we=1; cache_wa=j; cache_word=operand[j];
            end
`ifdef TEST_INTERLEAVE
            end
`endif
`endif
            @(negedge clk); weight=w; start=1;
`ifdef TEST_WRITE_WINDOWS
            cache_we=0;
`endif
            @(negedge clk); start=0;cycles=0;beats=0;streams=0;previews=0;
            while(!done && cycles<20000) begin
                if(preview) begin
                    if(pa!==previews[7:0]) $fatal(1,"preview address");
                    previews++;
                end
                if(pv) begin
                    if(pd!==gold[streams]) $fatal(1,"stream product %0d word %0d got %h expected %h",total,streams,pd,gold[streams]);
                    streams++;
                end
                // A group handoff may write a partial word before the final stream opens.
                if(we && previews!=0) begin
                    if(wa!==beats[7:0] || wd!==gold[beats]) $fatal(1,"product %0d word %0d got %h expected %h",total,beats,wd,gold[beats]);
                    beats++;
                end
                @(negedge clk);cycles++;
            end
            if(beats!=139 || previews!=139 || streams!=139 || !done) $fatal(1,"incomplete");
`ifdef TEST_FOLD512
            if(`TEST_FOLD512==2 && cycles!=(w==0 ? 164 : 18*w+170))
                $fatal(1,"unexpected service time weight=%0d cycles=%0d",w,cycles);
`endif
            if(seen[w]==0) $display("MULTIPLIER weight=%0d cycles=%0d",w,cycles);
            seen[w]++;
            foreach(gold[j]) begin
                product_re=1;product_addr=j;@(negedge clk);
                if(!pv || pd!==gold[j]) $fatal(1,"resident result %0d",j);
            end
            product_re=0;
`ifdef TEST_ONE_STORE
`define CHECK_RESIDENT_WRITE
`endif
`ifdef TEST_SAC1024
`define CHECK_RESIDENT_WRITE
`endif
`ifdef CHECK_RESIDENT_WRITE
            if(total==0) begin
                foreach(gold[j]) begin
                    write_addr=j; write_data=~gold[j]; product_we=1;
                    @(negedge clk);
                end
                product_we=0;
                for(int j=138;j>=0;j--) begin
                    product_addr=j; product_re=1; @(negedge clk);
                    if(!pv || pd!==~gold[j]) $fatal(1,"host result write at word %0d",j);
                end
                product_re=0;
            end
`endif
            total++;
        end
`ifdef EDGE_CASE_COUNT
        if(total!=`EDGE_CASE_COUNT) $fatal;
`else
        if(total!=400 || seen[67]!=100 || seen[76]!=300) $fatal;
`endif
        $display("MULTIPLIER PASS cases=%0d",total);$finish;
    end
endmodule
