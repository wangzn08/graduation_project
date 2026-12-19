// 第 36 轮。仅观察第 0 组有效解封。最后一个输入握手沿编号 0。
// 任务事件按接收信号的上升沿记录，乘积输出按寄存器更新后的同一沿记录。
`define T tb_tri_kem.dut
`define M tb_tri_kem.dut.pke.path.mul
module decaps_timeline;
    integer active=0, tick=0, last_fo=0, checked=0, writes=0;
    integer product=0, function_id, reuse, resident, begin_at;
    integer issue_at, issue_count, words, last_word, first_at, outputs;
    wire y_complete = `T.sampler.phase==`T.sampler.NEXT && `T.sampler.complete &&
                      !`T.sampler.enc && `T.sampler.group_id==0;
    wire half_complete = `T.sampler.phase==`T.sampler.CAPTURE && `T.sampler.enc &&
                         `T.sampler.group_id==2 && `T.sampler.count==`T.sampler.last[7:1];

    task automatic mark(input string name);
        $display("EVENT %s %0d",name,tick);
    endtask

    always @(posedge `T.clk) begin
        if(!`T.rst_n) begin active=0; product=0; end
        else if(`T.load && `T.last_load && `T.operation==`T.DECAPS) begin
            if(active) $fatal(1,"overlapping commands");
            active=1; tick=0; checked=0; last_fo=0; writes=0;
            mark("loaded");
        end else if(active) begin
            tick++;
`ifdef RETAIN
            if(`T.y_ready!==y_complete || `T.half_ready!==half_complete) $fatal(1,"sample boundary");
`endif
            if(y_complete) mark("y_ready");
            if(`T.sample_done && !`T.sampler.enc) mark("secret_done");
            if(`T.sample_early) mark("r1_early");
            if(half_complete) mark("r1_half");
            if(`T.state==`T.INIT) case(`T.job)
                `T.PUBLIC: mark("public_start");
                `T.HASH_H: mark("h_start");
                `T.HASH_G: mark("g_start");
                `T.EPHEMERAL: mark("reenc_start");
                `T.HASH_J: mark("j_start");
            endcase
            if(`T.state==`T.SQUEEZE && `T.avail && `T.squeeze_last) case(`T.job)
                `T.PUBLIC: mark("public_done");
                `T.HASH_H: mark("h_done");
                `T.HASH_J: mark("j_done");
            endcase
            if(`T.submit && `T.job==`T.HASH_H && `T.off_s==0) mark("s_submit");
            if(`T.write_s) begin
                if(`T.p_addr!==writes) $fatal(1,"nonsequential s");
                if(writes==0) mark("s_first");
                if(writes==`T.tail) mark("s_last");
                writes++;
            end
            if(`T.pke.rs_last) mark("rs_done");
            if(`T.check_qq) begin last_fo=tick; checked++; end
            if(`M.accept) begin
                if(product) $fatal(1,"overlapping products");
                product=1;
                begin_at=tick; issue_at=0; issue_count=0; words=0; last_word=0; first_at=0; outputs=0;
                function_id=`T.p_op; reuse=`M.keep;
`ifdef RETAIN
                resident=`M.resident;
`else
                resident=0;
`endif
            end else if(product) begin
                if(resident && `M.store) $fatal(1,"resident overwrite");
                if(`M.word_fire) begin words++; last_word=tick; end
                if(`M.running) begin
                    if(issue_count==0) issue_at=tick;
                    if(tick!=issue_at+issue_count) $fatal(1,"interrupted issue");
                    issue_count++;
                end
            end
            if(`T.out_valid) begin
                if(product || writes!=`T.d || checked!=2*`T.d-1) $fatal(1,"incomplete decapsulation");
                $display("EVENT fo_done %0d",last_fo);
                mark("output");
                active=0;
            end
        end
    end
    always @(negedge `T.clk) if(active && product) begin
        if(`M.out_valid) begin
            if(!outputs) first_at=tick;
            if(outputs!==`M.out_addr) $fatal(1,"nonsequential product output");
            outputs++;
        end
        if(`M.done) begin
            if(!`M.out_valid || outputs!=`T.d || words!=(resident?0:outputs)) $fatal(1,"length");
            $display("SPAN %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d",
                     function_id,reuse,resident,begin_at,issue_at,first_at,tick,words,last_word,issue_count);
            product=0;
        end
    end
endmodule
`undef M
`undef T
