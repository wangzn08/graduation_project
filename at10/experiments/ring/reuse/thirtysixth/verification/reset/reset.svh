// 第三十六轮。仅在临时 tb_tri_kem 中插入此片段，保留原命令、计时与逐字比对。
// 在上升沿确认事件，随后的下降沿拉低同步复位。无效拍仍驱动合法命令与输入。
integer reset_file;
reg [127:0] interrupted[0:1023];
task automatic interrupt_decaps(input integer target);
    integer level, variant_id, words, j, t, load_count, trigger, y_edge, low_edges;
    integer rs_phase, sample_phase, written;
    begin
        if($fscanf(reset_file,"%d %d %d",level,variant_id,words)!=3 ||
           level<0 || level>2 || words<1 || words>1024) $fatal(1,"reset stimulus header");
        for(j=0;j<words;j=j+1)
            if($fscanf(reset_file,"%h",interrupted[j])!=1) $fatal(1,"reset stimulus body");
        command(level,2);
        t=0; load_count=0; trigger=0; y_edge=0;
        while(!trigger) begin
            t++;
            in_valid=load_count<words;
            in_word=in_valid ? interrupted[load_count] : 128'bx;
            out_ready=0;
            @(posedge clk);
            if(t>160000 || cmd_ready!==0 || done!==0 || (target!=6 && out_valid!==0))
                $fatal(1,"reset target missed stage=%0d edge=%0d",target,t);
            if(in_ready && in_valid) load_count++;
            if(dut.early_dec) begin
                if(y_edge || !dut.y_ready) $fatal(1,"y_ready pulse");
                y_edge=t;
            end
            case(target)
                0: if(y_edge && dut.decoding && dut.p_op==dut.DECAPS &&
                    dut.background_q && dut.sampler.group_id==1 && dut.sampler.phase!=0 &&
                    dut.pke.path.mul.word_fire) trigger=1;
                1: if(dut.decoding && dut.pke.rs.phase==dut.pke.rs.UPDATE &&
                    dut.p_op==dut.KEYGEN && dut.background_q && dut.pke.path.mul.busy) trigger=1;
                2: if(dut.state==dut.ABSORB && dut.job==dut.HASH_H && dut.await_s &&
                    dut.advance && dut.background_q && dut.written_s==0) trigger=1;
                3: if(dut.submit && dut.job==dut.HASH_H && !dut.off_s[10] &&
                    dut.s_fetched && dut.off_s[9:1]<dut.written_s && dut.background_q) trigger=1;
                4: if(dut.resident && dut.pke.path.message_only && dut.pke.path.mul.running &&
                    dut.pke.path.mul.index==2 && !dut.pke.path.mul.writing &&
                    dut.job==dut.HASH_J && dut.background_q) trigger=1;
                5: if(dut.verify && dut.p_second && dut.check_q && dut.check_qq) trigger=1;
                6: if(out_valid && !out_ready && dut.mismatch) trigger=1;
                default: $fatal(1,"unknown stage");
            endcase
            rs_phase=dut.pke.rs.phase;
            sample_phase=dut.sampler.phase;
            written=(target==2 || target==3) ? dut.written_s : 0;
            @(negedge clk);
        end
        if(load_count!=words || !y_edge || y_edge>=t || dut.operation!==2)
            $fatal(1,"interrupted decapsulation");
        low_edges=1+target%3;
        rst_n=0; start=1; mode=0; op=0; in_valid=1; in_word='1; out_ready=1;
        repeat(low_edges) begin
            @(negedge clk);
            if({cmd_ready,in_ready,out_valid,out_word,done}!==0) $fatal(1,"ports under reset");
            if({dut.state,dut.background_q,dut.stream_h,dut.pending,dut.buffered,
                dut.decoding,dut.p_msg,dut.p_out,dut.p_done,dut.check_q,dut.check_qq,dut.mismatch,
                dut.pke.rs.phase,dut.pke.rm.valid,dut.pke.path.active,dut.pke.path.mul.busy,
                dut.pke.path.mul.running,dut.pke.path.mul.out_valid,dut.pke.path.mul.done,
                dut.sampler.phase,dut.sponge.phase}!==0) $fatal(1,"residual activity");
        end
        start=0; in_valid=0; out_ready=0; rst_n=1; #1;
        if(cmd_ready!==1 || {in_ready,out_valid,out_word,done}!==0) $fatal(1,"idle after reset");
        $display("RESET %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d",
                 target,level,variant_id,load_count,y_edge,t,low_edges,rs_phase,sample_phase,written);
    end
endtask
