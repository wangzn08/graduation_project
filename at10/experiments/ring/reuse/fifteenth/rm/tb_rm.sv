// 作用：逐拍核对 RM 符号、出队、占用及帧尾，插入复位并在下一拍重启。
// 第十五轮：原重叠装载 RTL 同步回放，每拍核对握手、有效、字节和帧尾。
// 第十四轮 OverlapRM：16 路重叠装载、四种输入节奏，所有预期数据和拍号均由独立脚本生成。
`timescale 1ns/1ps
module tb_rm;
    reg clk=0,rst_n=0,start=0,take=0;
    reg [1:0] mode;
    reg [127:0] data;
    wire valid,last;
    wire [7:0] symbol;
    hqc_tri_rm dut(.*);
    always #2 clk=~clk;
`ifdef COMPARE
    wire ref_valid,ref_last;
    wire [7:0] ref_symbol;
    hqc_tri_rm_ref prior(.valid(ref_valid),.last(ref_last),.symbol(ref_symbol),.*);
    // 空拍的内部移位数据可不同。对外端口（含无效期的保持值）逐拍比较。
    always @(posedge clk) begin
        #1;
        if({valid,last,symbol}!=={ref_valid,ref_last,ref_symbol})
            $fatal(1,"old/new outputs differ t=%0t",$time);
        if({dut.queued,dut.pop,dut.active,dut.flush,dut.todo}!==
           {prior.queued,prior.pop,prior.active,prior.flush,prior.todo})
            $fatal(1,"old/new control differs t=%0t",$time);
    end
`endif

    reg [127:0] words[0:449];
    reg [7:0] hard[0:89];
    integer arrivals[0:449],reads[0:449],outputs[0:89];
    integer f,frames,total,aborts,p,t,j,ns,n,k,m,pos,got,read_pos,cut,pass,limit,peak;
    integer phase,c;
    reg should_pop,should_give,should_sample;
    initial begin
        f=$fopen("cases.txt","r"); total=0; aborts=0;
        if(!f || $fscanf(f,"%d",frames)!=1) $fatal(1,"input");
        repeat(3) @(negedge clk);
        for(p=0;p<frames;p=p+1) begin
            if($fscanf(f,"%d %d %d %d",m,ns,n,cut)!=4) $fatal(1,"header");
            for(j=0;j<n;j=j+1)
                if($fscanf(f,"%h %d %d",words[j],arrivals[j],reads[j])!=3) $fatal(1,"word");
            for(j=0;j<ns;j=j+1)
                if($fscanf(f,"%h %d",hard[j],outputs[j])!=2) $fatal(1,"expected");
            for(pass=(cut>=0 ? 0 : 1);pass<2;pass=pass+1) begin
                @(negedge clk); rst_n=1; start=1; mode=m; take=0;
                @(posedge clk); #1;
                if(valid!==0 || last!==0 || dut.queued!==0) $fatal(1,"start");
                pos=0; got=0; read_pos=0; peak=0; phase=0; c=n/ns;
                limit=pass ? outputs[ns-1] : cut;
                for(t=0;t<=limit;t=t+1) begin
                    @(negedge clk); start=0; mode=3;
                    take=pos<n && arrivals[pos]==t;
                    data=take ? words[pos] : 128'bx;
                    should_pop=read_pos<n && reads[read_pos]==t;
                    should_give=got<ns && outputs[got]==t;
                    #1;
                    if(dut.pop!==should_pop) $fatal(1,"pop frame=%0d t=%0d",p,t);
                    // 从每个符号的末次读拍推回八个向量的准确时刻，检查倒序分配后的所有输入。
                    should_sample=phase<8*ns && t==reads[(phase/8+1)*c-1]+1+phase%8;
                    if(dut.active!==(should_sample ? 8-phase%8 : 0)) $fatal(1,"active frame=%0d t=%0d",p,t);
                    if(should_sample) begin
                        for(k=0;k<c;k=k+1)
                            if(dut.slices[k]!==words[(phase/8+1)*c-1-k][16*(phase%8)+:16])
                                $fatal(1,"lane frame=%0d t=%0d phase=%0d copy=%0d",p,t,phase,k);
                        phase=phase+1;
                    end
                    if(take) pos=pos+1;
                    if(should_pop) read_pos=read_pos+1;
                    @(posedge clk); #1;
                    if(dut.queued!==(pos-read_pos)) $fatal(1,"queued frame=%0d t=%0d",p,t);
                    if(pos-read_pos>peak) peak=pos-read_pos;
                    if(valid!==should_give || last!==(should_give && got==ns-1))
                        $fatal(1,"output timing frame=%0d t=%0d expected=%0d got=%b",p,t,outputs[got],valid);
                    if(valid) begin
                        if(symbol!==hard[got]) $fatal(1,"frame=%0d index=%0d",p,got);
                        got=got+1;
                    end
                end
                if(!pass) begin
                    @(negedge clk); rst_n=0; take=0;
                    @(posedge clk); #1;
                    if(valid!==0 || last!==0 || dut.queued!==0) $fatal(1,"reset");
                    aborts=aborts+1;
                end else begin
                    if(got!=ns || pos!=n || read_pos!=n || phase!=8*ns || !last) $fatal(1,"framing");
                    total=total+got;
                    $display("RM frame=%0d mode=%0d symbols=%0d peak=%0d last=%0d",p,m,got,peak,t-1);
                end
            end
        end
        @(negedge clk); take=0;
        repeat(20) begin
            @(posedge clk); #1;
            if(valid!==0 || last!==0 || dut.queued!==0) $fatal(1,"extra output");
        end
        $display("PASS frames=%0d symbols=%0d aborts=%0d",frames,total,aborts);
        $finish;
    end
endmodule
