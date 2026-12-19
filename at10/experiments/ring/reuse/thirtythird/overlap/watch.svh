// 第三十三轮并行对照。检查 J 吸收的同步读准备、FO 比较地址及两项任务共同收尾。
    integer common, blocked, reads_j, squeezes, cycles_j, pke_cycles, done_count;
    reg prepared;
    always @(posedge clk) begin
        prepared <= rst_n && dut.job==dut.HASH_J && dut.state==dut.PREP &&
                    dut.sponge_ready && !dut.verify;
        if(!rst_n || (start && cmd_ready)) begin
            common <= 0; blocked <= 0; reads_j <= 0; squeezes <= 0;
            cycles_j <= 0; pke_cycles <= 0; done_count <= 0;
        end else begin
            if(dut.background_q) begin
                if(dut.operation!=2 || dut.p_op!=1 || dut.job!=dut.HASH_J ||
                   dut.s_rd!==dut.p_next) $fatal(1,"background owner");
                pke_cycles <= pke_cycles+1;
                if(dut.p_done) done_count <= done_count+1;
            end
            if(dut.verify && (dut.u_rd!==dut.p_addr || dut.v_rd!==dut.p_addr))
                $fatal(1,"FO priority");
            if(dut.job==dut.HASH_J && dut.state>=dut.INIT && dut.state<=dut.SQUEEZE) begin
                cycles_j <= cycles_j+1;
                if(dut.background_q) common <= common+1;
                if(dut.state==dut.PREP && dut.sponge_ready && dut.verify)
                    blocked <= blocked+1;
                if(dut.state==dut.ABSORB) begin
                    if(!prepared || !dut.sponge_ready || dut.xi!==reads_j)
                        $fatal(1,"J without prepared read");
                    reads_j <= reads_j+1;
                end
                if(dut.state==dut.SQUEEZE && dut.avail) squeezes <= squeezes+1;
            end
            if(out_valid && dut.operation==2) begin
                if(dut.background_q || dut.verify || dut.check_q || done_count!=1 ||
                   reads_j!=7+4*dut.tail+dut.kw || squeezes!=4 || checked!=2*dut.tail+1)
                    $fatal(1,"early output");
                if(dut.io_idx==0 && out_ready)
                    $display("JOIN %0d %0d %0d %0d %0d %0d",n,common,blocked,reads_j,cycles_j,pke_cycles);
            end
        end
    end

    // 仅在附加的重启测试使用。送入同一条解封装请求，确认复位清空两项任务后重新发送。
    task automatic restart_parallel;
        integer a;
        begin
            command(m,operation);
            for(a=0;a<ni;a=a+1) begin
                if(!in_ready) $fatal(1,"restart input");
                in_valid=1; in_word=stimulus[a]; @(negedge clk);
            end
            in_valid=0;
            a=0;
            while(!(dut.background_q && dut.job==dut.HASH_J && dut.state==dut.PREP &&
                    dut.sponge_ready && dut.xi>=20)) begin
                if(out_valid || done || a>160000) $fatal(1,"restart point");
                a=a+1; @(negedge clk);
            end
            $display("ABORT %0d %0d %0d",m,dut.xi,common);
            rst_n=0;
            repeat(3) begin
                @(negedge clk);
                if({dut.background_q,dut.check_q,dut.mismatch,out_valid,done,in_ready,cmd_ready}!==0 ||
                   dut.state!==dut.IDLE || out_word!==0) $fatal(1,"parallel reset");
            end
            rst_n=1;
            repeat(5) begin
                @(negedge clk);
                if(out_valid || done || in_ready || dut.running) $fatal(1,"stale response");
            end
        end
    endtask
