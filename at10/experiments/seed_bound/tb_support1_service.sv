// 作用：核对原末位置预取策略下 Support1 的精确服务周期公式。
// 迭代：AT10 覆盖 67 至 202 次尝试、不同拒绝位置和输入停顿，沿用候选整机库。
`timescale 1ns/1ps
module tb_support1_service;
    bit clk, rst_n, start, valid;
    always #5 clk = ~clk;
    wire ready, done, final_valid;
    wire [6:0] final_addr;
    wire [14:0] final_data;
    wire [15:0] used;
    int attempts, placement, sent;
    reg [63:0] word_in;
    function automatic int candidate(input int i);
        int rejects, first;
        rejects=attempts-67;
        case (placement)
            0: first=0;
            1: first=33;
            default: first=66;
        endcase
        if (i<first) return 128+i;
        if (i<first+rejects) return i%2==0 || first==0 ? 16767881 : 128;
        return 128+i-rejects;
    endfunction
    always_comb begin
        for (int b=0;b<8;b++)
            word_in[b*8+:8]=candidate((sent*8+b)/3) >> (8*((sent*8+b)%3));
    end
    hqc_sampler_fast #(.N(17669),.LOGN(15),.MAX_W(76),.SUPPORT1_ONLY(1),
        .RANGE_PIPELINE(0),.SINGLE_INDEX_SCAN(1),.SCAN_WRITES(1)) dut(
        .clk,.rst_n,.start,.stype(1'b0),.weight(7'd67),
        .scan_start(1'b0),.scan_valid(1'b0),.scan_index(15'd0),
        .rand_data(word_in),.rand_valid(valid),.rand_last(1'b0),.rand_ready(ready),
        .idx_re(4'd0),.idx_raddr_flat(28'd0),.dense_re(1'b0),.dense_addr(8'd0),
        .rand_bytes_used(used),.final_idx_valid(final_valid),.final_idx_addr(final_addr),
        .final_idx_data(final_data),.done);
    task automatic check(input int a, kind, stall);
        int clocks, waits, splits, accepts;
        clocks=0; waits=0; splits=0; accepts=0;
        for(int c=0;c<a;c++) if ((3*c)%8>=6) splits++;
        attempts=a; placement=kind; sent=0; valid=0; start=1;
        @(negedge clk); start=0;
        while (!done && clocks<4096) begin
            valid=stall==0 || clocks%7>1;
            @(posedge clk);
            if (dut.s1_assembly_slot && !dut.s1_get_fire) waits++;
            if (final_valid) begin
                if (final_addr!==accepts[6:0] || final_data!==15'(128+accepts))
                    $fatal(1,"wrong final index a=%0d slot=%0d",a,accepts);
                accepts++;
            end
            if(valid && ready) sent<=sent+1;
            @(negedge clk); clocks++;
        end
        if(!done || accepts!=67 || used!==16'(3*a) || clocks!=2*a+splits+waits+2)
            $fatal(1,"service mismatch a=%0d kind=%0d clocks=%0d splits=%0d waits=%0d",a,kind,clocks,splits,waits);
        valid=0;
        @(negedge clk);
    endtask
    initial begin
        repeat(3) @(negedge clk);
        rst_n=1;
        for(int a=67;a<=202;a++)
            for(int kind=0;kind<3;kind++)
                for(int stall=0;stall<2;stall++) check(a,kind,stall);
        $display("SUPPORT1 SERVICE PASS cases=816 attempts=67..202");
        $finish;
    end
endmodule
