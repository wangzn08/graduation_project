// 第三十六轮。对每个输入位编码行号、列号，逐拍验证拼字及三档末位屏蔽。
module tb_pack;
    reg clk=0,rst=1,accept=0,finish_row=0;
    reg [741:0] sum;
    reg [1:0] family;
    reg [8:0] tail;
    wire done,out_valid,old_done,old_valid;
    wire [8:0] out_addr,old_addr;
    wire [127:0] out_word,old_word;
    baseline_pack old(.done(old_done),.out_valid(old_valid),
                      .out_addr(old_addr),.out_word(old_word),.*);
    new_pack dut(.*);
    integer n,rows,seen,plane,level,row,step,j,bitno,src_row,src_col;
    reg [127:0] expected;

    function automatic bit tag(input integer idx, input integer p);
        if(p==16)tag=0;
        else if(p==17)tag=1;
        else tag=((idx+1)>>p)&1;
    endfunction

    task automatic tick;
        begin
            #1 clk=1;
            #1 clk=0;
            if({out_valid,done}!=={old_valid,old_done})
                $fatal(1,"timing mismatch");
            if(out_valid)begin
                if({out_addr,out_word}!=={old_addr,old_word})
                    $fatal(1,"changed word %0d",seen);
                if(out_addr!==seen || done!==(seen==tail))
                    $fatal(1,"address or done %0d",seen);
                for(j=0;j<128;j=j+1)begin
                    bitno=seen*128+j;
                    src_row=bitno/736;
                    if(src_row>=rows)src_row=rows-1;
                    src_col=bitno-src_row*736;
                    expected[j]=bitno<n && tag(src_row*742+src_col,plane);
                end
                if(out_word!==expected)$fatal(1,"n=%0d word %0d plane %0d",n,seen,plane);
                seen=seen+1;
            end else if(done!==0 || out_valid!==0)$fatal(1,"spurious done");
        end
    endtask

    initial begin
        tick();
        rst=0;
        for(level=0;level<3;level=level+1)begin
            family=level;
            n=level==0 ? 17669 : level==1 ? 35851 : 57637;
            rows=level==0 ? 24 : level==1 ? 49 : 79;
            tail=(n-1)/128;
            for(plane=0;plane<18;plane=plane+1)begin
                seen=0;
                accept=1;
                tick();
                accept=0;
                for(row=0;row<rows;row=row+1)begin
                    for(j=0;j<742;j=j+1)sum[j]=tag(row*742+j,plane);
                    finish_row=1;
                    tick();
                    finish_row=0;
                    for(step=0;step<8;step=step+1)tick();
                end
                if(seen!==tail+1)$fatal(1,"truncated sequence");
            end
            $display("PACK %0d %0d %0d %0d", n, rows, seen, plane);
        end
        $finish;
    end
endmodule
