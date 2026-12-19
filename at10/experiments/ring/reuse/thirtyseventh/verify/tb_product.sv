// 第 37 轮。独立乘法器的端口回放，逐拍检查输入握手和自然序输出。
// 以启动上升沿为第 0 拍。允许按输入文件在装载、延拓或输出期间同步复位。
module tb_product;
    logic clk=0, rst_n=0, start=0, keep, resident, put=0, in_valid=0;
    logic [1:0] mode;
    logic [7:0] weight;
    logic [15:0] position;
    logic [127:0] in_word;
    wire put_ready, in_ready, out_valid, busy, done;
    wire [8:0] out_addr;
    wire [127:0] out_word;
    hqc_six_product dut(.*);
    always #5 clk=~clk;

    integer f,id,n,w,words,reuse_pos,reuse_dense,gap,abort_phase;
    integer i,j,r,cycles,first_out,count,aborts,aborted,flex;
    reg [15:0] support[0:149];
    reg [127:0] vec[0:450], ans[0:450];
    integer expected[0:450];

    task automatic check_idle;
        if ({busy,done,out_valid,in_ready,put_ready} !== 5'd0)
            $fatal(1,"case %0d unexpected active port while idle/reset",id);
    endtask

    initial begin
        flex=$test$plusargs("flex");
        f=$fopen("input.txt","r");
        if (!f) $fatal(1,"input.txt missing");
        count=0; aborts=0;
        repeat (20) @(negedge clk);
        check_idle();
        rst_n=1;
        while ($fscanf(f,"%d %d %d %d %d %d %d",id,n,w,reuse_pos,reuse_dense,gap,abort_phase)==7) begin
            mode=n==17669 ? 0 : n==35851 ? 1 : 2;
            weight=w; keep=reuse_pos; resident=reuse_dense;
            words=(n+127)/128;
            for (i=0; i<w; i=i+1)
                if ($fscanf(f,"%h",support[i])!=1) $fatal(1,"support");
            for (j=0; j<words; j=j+1)
                if ($fscanf(f,"%h %h %d",vec[j],ans[j],expected[j])!=3) $fatal(1,"word");

            start=1;
            @(negedge clk);
            start=0; cycles=0; first_out=0; i=0; j=0; r=0; aborted=0;
            if ({busy,out_valid,done}!==3'b100) $fatal(1,"case %0d start",id);
            while (!done && !aborted && cycles<50000) begin
                if (!put) put=!keep && i<w && (!gap || cycles%3!=0);
                if (!in_valid) in_valid=!resident && j<words && (!gap || cycles%5!=1);
                position=put ? support[i] : 0;
                in_word=in_valid ? vec[j] : 0;
                @(posedge clk);
                if (busy!==1 || (keep && put_ready!==0) || (resident && in_ready!==0))
                    $fatal(1,"case %0d reuse/busy at %0d",id,cycles);
                if (!flex && (put_ready!==(!keep && i<w) || in_ready!==(!resident && j<words)))
                    $fatal(1,"case %0d ready at %0d",id,cycles);
                if (put && put_ready) begin i++; put<=0; end
                if (in_valid && in_ready) begin j++; in_valid<=0; end
                @(negedge clk);
                cycles++;
                if ((^({out_valid,done,busy}))===1'bx || busy!==1)
                    $fatal(1,"case %0d controls at %0d",id,cycles);
                if (!flex && out_valid!==(cycles==expected[r]))
                    $fatal(1,"case %0d word %0d at %0d want cycle %0d",id,r,cycles,expected[r]);
                if (out_valid) begin
                    if (r==0) first_out=cycles;
                    if (r>=words || out_addr!==r || out_word!==ans[r])
                        $fatal(1,"case %0d word %0d got %d %032x want %032x",id,r,out_addr,out_word,ans[r]);
                    r++;
                end
                if (done!==(r==words)) $fatal(1,"case %0d done at %0d",id,cycles);
                if ((abort_phase==1 && j==386) || (abort_phase==2 && j==words && cycles==words+2) ||
                    (abort_phase==3 && r==2)) begin
                    rst_n=0; put=0; in_valid=0;
                    @(negedge clk);
                    check_idle();
                    rst_n=1; aborted=1; aborts++;
                end
            end
            if (aborted!=(abort_phase!=0) || (!aborted && (!done || i!=(keep?0:w) || j!=(resident?0:words))))
                $fatal(1,"case %0d incomplete request",id);
            $display("RING %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d",
                id,n,w,reuse_pos,reuse_dense,gap,abort_phase,first_out,cycles,r,i,j);
            count++;
            @(negedge clk);
            check_idle();
        end
        if (count==0 || !$feof(f)) $fatal(1,"input parse");
        $display("PASS %0d %0d",count-aborts,aborts);
        $finish;
    end
endmodule
