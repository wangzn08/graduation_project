// 第三十四轮。仅使用端口，对照逐字的 GF(2) 循环卷积结果。
module tb_six;
    logic clk=0, rst_n=0, start=0, keep, put=0, in_valid=0;
    logic [1:0] mode;
    logic [7:0] weight;
    logic [15:0] position;
    logic [127:0] in_word;
    wire put_ready,in_ready,out_valid,busy,done;
    wire [8:0] out_addr;
    wire [127:0] out_word;
    hqc_six_product dut(.*);
    always #5 clk=~clk;
    integer f,id,n,w,words,again,gap,i,j,r,cycles,first_out;
    reg [15:0] support[0:149];
    reg [127:0] vec[0:450],ans[0:450];
    initial begin
        repeat (20) @(negedge clk);
        rst_n=1;
        f=$fopen("input.txt","r");
        id=0;
        while($fscanf(f,"%d %d %d %d\n",n,w,again,gap)==4)begin
            mode=n==17669 ? 0 : n==35851 ? 1 : 2;
            weight=w; keep=again; words=(n+127)/128;
            for(i=0;i<w;i++)if($fscanf(f,"%h",support[i])!=1)$fatal(1,"support");
            for(i=0;i<words;i++)if($fscanf(f,"%h %h",vec[i],ans[i])!=2)$fatal(1,"word");
            start=1;
            @(negedge clk);
            start=0; cycles=0; i=again?w:0; j=0; r=0;
            while(!done && cycles<12000)begin
                put=i<w && (!gap || cycles%3!=0);
                in_valid=j<words && (!gap || cycles%5!=1);
                position=put?support[i]:0; in_word=in_valid?vec[j]:0;
                @(posedge clk);
                if(put && put_ready)i++;
                if(in_valid && in_ready)j++;
                @(negedge clk);
                cycles++;
                if(out_valid)begin
                    if(r==0)first_out=cycles;
                    if(out_addr!==r || out_word!==ans[r])
                        $fatal(1,"case %0d word %0d got %d %032x want %032x",id,r,out_addr,out_word,ans[r]);
                    r++;
                end
            end
            if(!done || !out_valid || r!=words || i!=w || j!=words)$fatal(1,"handshake");
            $display("RING %0d %0d %0d %0d %0d %0d %0d %0d",id,n,w,again,gap,first_out,cycles,r);
            id++;
        end
        @(negedge clk);
        if(busy || out_valid || id==0)$fatal(1,"idle");
        $display("PASS %0d",id);
        $finish;
    end
endmodule
