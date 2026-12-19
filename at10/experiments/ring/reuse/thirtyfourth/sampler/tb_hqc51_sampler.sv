// 作用：同一实例跨档运行，逐项校验候选去重、字流消耗、支撑地址和向量。
// 第三十四轮：同一台分别驱动两版采样器，供数模拟共享 SHAKE256 的置换间隔。
module tb_hqc51_sampler;
    reg clk=0, rst_n=0, start=0, encryption, avail=0;
    reg [1:0] mode;
    reg [63:0] word;
    reg [7:0] pos_addr=0;
    reg [9:0] vec_addr=0;
    wire take, done;
    wire [15:0] position;
    wire [127:0] vector;
    hqc_tri_support dut(.*);
    always #5 clk = !clk;
    reg [63:0] stream[0:4095], leftover;
    reg [15:0] indices[0:449];
    reg [127:0] expected[0:1023];
    integer f, trials, trial, m, enc, weight, words, tail, i, j, addr, total, pace, remain;
    integer sent, saved, ticks, rejects, retries, patches, stalls, ready_at;

    // 分别在取字和倒序冲突时中止一次。正式样本之间不复位。
    task automatic abort_request(input bit reverse);
        begin
            mode=2; encryption=reverse; start=1; avail=0;
            @(negedge clk); start=0; word=reverse ? 64'hffffffffffffffff : 64'd0; avail=1;
            ticks=0;
            while(!(reverse ? (dut.phase==7 && dut.hit) : (dut.phase==2 && take))) begin
                @(negedge clk); ticks=ticks+1;
                if(ticks>5000 || done) $fatal(1,"reset target");
            end
            if(!reverse) repeat(5) @(negedge clk);
            rst_n=0; avail=0;
            repeat(2) @(negedge clk);
            if(take!==0 || done!==0 || dut.phase!==0) $fatal(1,"reset");
            rst_n=1;
        end
    endtask

    initial begin
        f=$fopen("samples.txt","r");
        if(!f || $fscanf(f,"%d",trials)!=1) $fatal(1,"samples");
        repeat(3) @(negedge clk);
        rst_n=1;
        abort_request(0);
        abort_request(1);
        for(trial=0;trial<trials;trial=trial+1) begin
            if($fscanf(f,"%d%d%d%d%d%d%d%h",m,enc,weight,words,tail,pace,remain,leftover)!=8)
                $fatal(1,"missing sample metadata");
            total=weight*(2+enc);
            for(i=0;i<words;i=i+1)
                if($fscanf(f,"%h",stream[i])!=1) $fatal(1,"input stream");
            for(i=0;i<1024;i=i+1) expected[i]=0;
            for(i=0;i<total;i=i+1) begin
                if($fscanf(f,"%d",indices[i])!=1) $fatal(1,"expected support");
                if(i>=weight) begin
                    addr=(i>=2*weight ? 512 : 0)+indices[i][15:7];
                    expected[addr][indices[i][6:0]]=1;
                end
            end
            sent=0; saved=0; ticks=0; rejects=0; retries=0; patches=0; stalls=0;
            mode=m; encryption=enc; start=1; avail=0;
            @(negedge clk);
            start=0; mode=3; encryption=!enc;
            // 32 字节种子含末拍共 5 字，每字两拍，随后置换 24 拍。
            ready_at=pace==1 ? 34 : 0;
            while(done!==1) begin
                if(ticks>90000 || (take && sent==words)) $fatal(1,"timeout or overdraw %0d",trial);
                avail=sent<words && ticks>=ready_at;
                word=avail ? stream[sent] : 64'bx;
                @(posedge clk);
                if(take && !avail) stalls=stalls+1;
                if(take && avail) begin
                    sent=sent+1;
                    if(pace==1 && sent%17==0) ready_at=ticks+25;
                    if(pace==2) ready_at=ticks+1+((sent%13==0) ? 53 : (sent*7)%8);
                end
                if(!enc && dut.phase==2 && dut.fill>=3 && dut.reservoir[23:0]>=dut.threshold)
                    rejects=rejects+1;
                if(!enc && dut.phase==8 && dut.hit) retries=retries+1;
                if(enc && dut.phase==7 && dut.hit) patches=patches+1;
                if(dut.save) begin
                    j=enc ? weight-1-saved%weight : saved%weight;
                    if(dut.group_id!==saved/weight || dut.count!==j ||
                       dut.index!==indices[(saved/weight)*weight+j])
                        $fatal(1,"support trial=%0d save=%0d",trial,saved);
                    saved=saved+1;
                end
                ticks=ticks+1;
                @(negedge clk);
            end
            avail=0;
            if(sent!=words || saved!=total || dut.fill!==remain || dut.reservoir!=={24'd0,leftover})
                $fatal(1,"consumed stream or support length trial=%0d",trial);
            for(j=0;j<=enc;j=j+1) for(i=0;i<=tail;i=i+1) begin
                pos_addr=i; vec_addr=j*512+i;
                @(negedge clk);
                if(done!==0 || take!==0 || vector!==expected[vec_addr] ||
                   (i<weight && position!==indices[i]))
                    $fatal(1,"readback trial=%0d addr=%0d",trial,vec_addr);
            end
            // 包含 INIT 发令沿和上层看见 done 的沿，对齐 KEM 的采样阶段。
            $display("SAMPLE %0d %0d %0d %0d %0d %0d %0d %0d",trial,sent,saved,rejects,retries,patches,stalls,ticks+2);
        end
        if($fscanf(f,"%d",i)==1) $fatal(1,"unexpected input");
        $display("SAMPLER PASS trials=%0d resets=2",trials);
        $finish;
    end
endmodule
