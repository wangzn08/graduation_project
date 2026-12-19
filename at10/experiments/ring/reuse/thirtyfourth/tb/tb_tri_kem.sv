// 第三十三轮：同一实例依次切换三档，按握手逐字验证外部可见结果和背压保持。
// 第三十四轮：公用端口驱动，TRI_PORTS 用于布线网表，禁用层次监视并等待全局复位。
// 计时区间、背压序列和错例顺序保持不变。另核对命令元数据和复位后的接口状态。
module tb_tri_kem;
    reg clk=0, rst_n=0, start=0, in_valid=0, out_ready=0;
    reg [1:0] mode=0, op=0;
    reg [127:0] in_word;
    wire [127:0] out_word;
    wire cmd_ready, in_ready, out_valid, done;
    hqc_tri_kem dut(.*);
    always #5 clk = !clk;
    reg [127:0] stimulus[0:1023], expected[0:1023], held;
    integer n, f, i, j, total, m, operation, variant, ni, no, stall, sent, got, elapsed;
    integer waiting, input_stalls, output_stalls, hits, rejects, patches;
    integer last_load, first_output, core_edges, saved, checked;
`ifndef TRI_PORTS
    always @(posedge clk) if(rst_n) begin
        if(dut.sampler.save) saved <= saved+1;
        if(dut.check_q) checked <= checked+1;
        if(dut.sampler.phase==8 && !dut.sampler.enc && dut.sampler.hit) hits <= hits+1;
        if(dut.sampler.phase==2 && !dut.sampler.enc && dut.sampler.fill>=3 &&
           dut.sampler.reservoir[23:0]>=dut.sampler.threshold) rejects <= rejects+1;
        if(dut.sampler.phase==7 && dut.sampler.hit) patches <= patches+1;
    end
`endif
    task automatic command(input [1:0] level, input [1:0] request);
        begin
            mode=level; op=request; start=1; #1;
            if(cmd_ready!==1) $fatal(1,"command refused");
            @(negedge clk);
            mode=3; op=3; start=0;
        end
    endtask
    initial begin
        f=$fopen("vectors.txt","r");
        if(!f || $fscanf(f,"%d",total)!=1 || total<1) $fatal(1,"vectors");
`ifdef TRI_PORTS
        wait(glbl.GSR===1'b0);
`endif
        repeat(4) @(negedge clk);
        rst_n=1;
        for(i=0;i<2;i=i+1) begin
            mode=i ? 0 : 3; op=i ? 3 : 0; start=1; #1;
            if({cmd_ready,in_ready,out_valid,done,out_word}!==0) $fatal(1,"illegal command");
            @(negedge clk);
        end
        // 中断一次正在取样的请求。后续所有命令之间均不复位。
        command(2,0);
        in_valid=1; in_word=0; repeat(2) @(negedge clk);
        in_valid=0; repeat(740) @(negedge clk);
        if(out_valid!==0 || done!==0) $fatal(1,"reset target");
`ifndef TRI_PORTS
        if(dut.sampler.phase==0) $fatal(1,"expected active sampler");
`endif
        rst_n=0;
        repeat(3) begin
            @(negedge clk);
            if({cmd_ready,in_ready,out_valid,done,out_word}!==0) $fatal(1,"reset visibility");
        end
        rst_n=1;
        $display("CONTROL invalid_commands=2 reset=1");
        for(n=0;n<total;n=n+1) begin
            if($fscanf(f,"%d %d %d %d %d %d",m,operation,variant,ni,no,stall)!=6)
                $fatal(1,"truncated command");
            if(ni<1 || ni>1024 || no<1 || no>1024) $fatal(1,"command length");
            $display("VECTOR %0d %0d %0d %0d %0d %0d %0d",n,m,operation,variant,ni,no,stall);
            for(i=0;i<ni;i=i+1)
                if($fscanf(f,"%h",stimulus[i])!=1) $fatal(1,"truncated input");
            for(i=0;i<no;i=i+1)
                if($fscanf(f,"%h",expected[i])!=1) $fatal(1,"truncated output");
            sent=0; got=0; waiting=0; input_stalls=0; output_stalls=0;
            elapsed=1; hits=0; rejects=0; patches=0;
            last_load=0; first_output=0; saved=0; checked=0;
            command(m,operation);
            while(done!==1) begin
                if(elapsed>160000) $fatal(1,"timeout %0d",n);
                // 忙时给出合法但不同的档位、操作和脉冲，不应影响进行中的命令。
                start=elapsed%113==3 || elapsed==1;
                mode=(m+1)%3; op=(operation+1)%3;
                in_valid=sent<ni && (!stall || elapsed%7!=2);
                in_word=in_valid ? stimulus[sent] : 128'bx;
                out_ready=!stall || (elapsed%5!=1 && elapsed%5!=2);
                @(posedge clk);
                if(cmd_ready!==0 || (out_valid!==0 && out_valid!==1) ||
                   (in_ready!==0 && in_ready!==1) || (!out_valid && out_word!==0))
                    $fatal(1,"busy protocol");
                if(in_ready) begin
                    if(sent>=ni) $fatal(1,"extra input");
                    if(in_valid) begin sent=sent+1; last_load=elapsed; end
                    else input_stalls=input_stalls+1;
                end
                if(waiting && (!out_valid || held!==out_word)) $fatal(1,"stalled data");
                waiting=out_valid && !out_ready;
                if(waiting) begin held=out_word; output_stalls=output_stalls+1; end
                if(out_valid) begin
                    if(sent!=ni) $fatal(1,"output before all inputs");
                    if(first_output==0) first_output=elapsed;
                    if(got>=no || out_word!==expected[got]) begin
                        $display("MISMATCH cmd=%0d mode=%0d op=%0d variant=%0d word=%0d",n,m,operation,variant,got);
                        $display("observed=%032h expected=%032h",out_word,expected[got]);
                        $fatal(1,"output mismatch");
                    end
                    if(out_ready) got=got+1;
                end
                elapsed=elapsed+1;
                @(negedge clk);
            end
            start=0; in_valid=0; out_ready=0;
            if(sent!=ni || got!=no || out_valid || waiting) $fatal(1,"length or finish");
`ifndef TRI_PORTS
            if(operation==2 && dut.mismatch!==(variant!=0)) $fatal(1,"FO mismatch");
`endif
            core_edges=first_output-last_load-1;
            if(last_load!=ni+input_stalls || core_edges<=0 ||
               elapsed!=1+last_load+core_edges+no+output_stalls) $fatal(1,"timing boundary");
            $display("TIMING %0d %0d %0d %0d %0d %0d",n,last_load,first_output,core_edges,saved,checked);
            $display("PASS %0d %0d %0d %0d %0d %0d %0d %0d", n,elapsed,input_stalls,output_stalls,hits,rejects,patches,got);
        end
        if($fscanf(f,"%d",j)==1) $fatal(1,"trailing vector");
        $display("TRI KEM PASS commands=%0d invalid_commands=2 reset=1",total);
        $finish;
    end
endmodule
