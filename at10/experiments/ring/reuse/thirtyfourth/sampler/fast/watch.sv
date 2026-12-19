// 第三十四轮第二版：旁路观测双口清表和相邻写前递，只读取测试台与 DUT。
module tb_sampler_watch;
    integer clear_cycles=0, clear_words=0, forward=0, patches=0, simultaneous=0, probes=0;
    wire [3:0] phase=tb_hqc51_sampler.dut.phase;
    wire [9:0] wa=tb_hqc51_sampler.dut.wr;
    wire [9:0] wb=tb_hqc51_sampler.dut.rd;
    wire [9:0] requested={tb_hqc51_sampler.dut.bank,tb_hqc51_sampler.dut.candidate[15:7]};
    wire [6:0] bit_index=tb_hqc51_sampler.dut.index[6:0];
    wire [127:0] expected_update=tb_hqc51_sampler.dut.bitmap[wa] | (128'b1<<bit_index);
    always @(posedge tb_hqc51_sampler.clk) begin
        if(tb_hqc51_sampler.rst_n && tb_hqc51_sampler.trial>=0 &&
           tb_hqc51_sampler.trial<tb_hqc51_sampler.trials) begin
            if(tb_hqc51_sampler.dut.clearing) begin
                if(wa[0]!==0 || wb!==(wa+1'b1) || tb_hqc51_sampler.dut.data!==0)
                    $fatal(1,"clear ports");
                clear_cycles=clear_cycles+1;
                clear_words=clear_words+1+(tb_hqc51_sampler.dut.addr!=tb_hqc51_sampler.dut.tail_pair);
            end
            if(phase==5) begin
                probes=probes+1;
                if(tb_hqc51_sampler.dut.prior!==tb_hqc51_sampler.dut.bitmap[requested])
                    $fatal(1,"stale bitmap word");
                if(tb_hqc51_sampler.dut.forwarded) forward=forward+1;
            end
            if(tb_hqc51_sampler.dut.save) begin
                if(tb_hqc51_sampler.dut.data!==expected_update ||
                   tb_hqc51_sampler.dut.bitmap[wa][bit_index]!==0) $fatal(1,"invalid new bitmap word");
                if(tb_hqc51_sampler.dut.has_next &&
                   tb_hqc51_sampler.dut.bypass!==(wa==wb)) $fatal(1,"read/write collision");
            end
            if(tb_hqc51_sampler.dut.patch) patches=patches+1;
            if(tb_hqc51_sampler.take && tb_hqc51_sampler.avail && tb_hqc51_sampler.dut.issue)
                simultaneous=simultaneous+1;
        end
    end
    final $display("WATCH %0d %0d %0d %0d %0d %0d",clear_cycles,clear_words,probes,forward,patches,simultaneous);
endmodule
