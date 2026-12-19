// 作用：用逐个候选构造的边界输入检查采样位置和写回位图。
// 第三十三轮：同一实例切档、跨字拼接、阈值拒绝、重复重试及反序冲突回退。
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
    reg [63:0] stream[0:255];
    reg [15:0] indices[0:449];
    reg [127:0] expected[0:1023];
    integer f, trial, m, enc, weight, words, tail, i, addr, j, total;
    integer sent, saved, ticks, rejects, retries, patches, stalls;

    initial begin
        f=$fopen("samples.txt","r");
        if(!f) $fatal(1,"samples");
        repeat(3) @(negedge clk);
        rst_n=1;
        for(trial=0;trial<6;trial=trial+1) begin
            if($fscanf(f,"%d%d%d%d%d",m,enc,weight,words,tail)!=5)
                $fatal(1,"missing sample metadata");
            total=weight*(2+enc);
            for(i=0;i<words;i=i+1)
                if($fscanf(f,"%h",stream[i])!=1) $fatal(1,"input stream");
            for(i=0;i<1024;i=i+1) expected[i]=0;
            for(i=0;i<total;i=i+1) begin
                if($fscanf(f,"%d",indices[i])!=1) $fatal(1,"expected support");
                // 第一组保留位置表，其余两组各自保留位图。
                if(i>=weight) begin
                    addr=(i>=2*weight ? 512 : 0)+indices[i][15:7];
                    expected[addr][indices[i][6:0]]=1;
                end
            end
            sent=0; saved=0; ticks=0; rejects=0; retries=0; patches=0; stalls=0;
            mode=m; encryption=enc; start=1;
            @(negedge clk);
            start=0; mode=3; encryption=!enc;
            while(done!==1) begin
                if(ticks>12000 || (take && sent==words)) $fatal(1,"sampler timeout or overdraw");
                avail=take && ticks%5!=2 && ticks%5!=3;
                word=avail ? stream[sent] : 64'bx;
                @(posedge clk);
                if(take && avail) sent=sent+1;
                if(take && !avail) stalls=stalls+1;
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
            if(sent!=words || saved!=total || stalls==0) $fatal(1,"incomplete sampler");
            for(j=0;j<=enc;j=j+1) for(i=0;i<=tail;i=i+1) begin
                pos_addr=i;
                vec_addr=j*512+i;
                @(negedge clk);
                if(done!==0 || take!==0 || vector!==expected[vec_addr] ||
                   (i<weight && position!==indices[i]))
                    $fatal(1,"readback trial=%0d addr=%0d",trial,vec_addr);
            end
            $display("SAMPLE %0d %0d %0d %0d %0d %0d %0d %0d",m,enc,sent,saved,rejects,retries,patches,stalls);
        end
        $finish;
    end
endmodule
