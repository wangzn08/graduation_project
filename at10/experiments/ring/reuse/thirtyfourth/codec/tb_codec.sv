// 第三十四轮：三档切换时并行检查 RS/RM 编码和带噪输入的完整译码。
`timescale 1ns/1ps
module tb_codec;
    reg clk=0, rst_n=0, start=0, take=0, load=0, advance=0;
    reg [1:0] mode;
    reg [7:0] data;
    reg [127:0] word_in;
    wire ready, give, final_rm, valid, last;
    wire [7:0] symbol, octet;
    wire [4:0] address;
    wire [127:0] encoded;
    hqc_tri_encode tx(clk,rst_n,start,mode,load,data,advance,ready,encoded);
    hqc_tri_rm rm(clk,rst_n,start,mode,take,word_in,give,symbol,final_rm);
    hqc_rs_forward rs(clk,rst_n,start,mode,give,symbol,valid,address,octet,last);
    always #5 clk=~clk;

    reg [127:0] rx[0:449], expected[0:449];
    reg [255:0] msg, decoded;
    reg [719:0] rm_ref;
    integer arrival[0:449];
    integer file_in, count, frame, m, n, k, words, cut, lat, rs_lat;
    integer i, t, pass, sent, put, read_idx, symbols, got, end_in, end_rm, end_rs, end_load;
    integer total=0, errors=0, peak, resets=0;
    initial begin
        file_in=$fopen("streams.txt","r");
        if(!file_in || $fscanf(file_in,"%d",count)!=1) $fatal(1,"missing streams");
        repeat(4) @(negedge clk);
        for(frame=0;frame<count;frame=frame+1) begin
            if($fscanf(file_in,"%d %d %d %d %d %d %d %h %h %h",
                       m,n,k,words,cut,lat,rs_lat,msg,rm_ref,decoded)!=10) $fatal(1,"frame header");
            for(i=0;i<words;i=i+1) begin
                if($fscanf(file_in,"%d %h %h",arrival[i],rx[i],expected[i])!=3) $fatal(1,"word");
            end
            for(pass=cut<0;pass<2;pass=pass+1) begin
                rst_n=1; start=1; mode=m; load=0; take=0; advance=0;
                @(negedge clk);
                if(ready!==0 || give!==0 || final_rm!==0 || valid!==0 || last!==0) $fatal(1,"launch");
                start=0; mode=3; t=0; sent=0; put=0; read_idx=0; symbols=0; got=0;
                end_in=-1; end_rm=-1; end_rs=-1; end_load=-1; peak=0;
                while((pass && (got<k || read_idx<words)) || (!pass && t<cut)) begin
                    if(t>13000) $fatal(1,"timeout frame %0d",frame);
                    load=sent<words+1 && ((frame%2==0) || (t%5!=1));
                    data=(load && sent<k) ? msg[sent*8+:8] : 8'hxx;
                    take=put<words && arrival[put]==t;
                    word_in=take ? rx[put] : 128'bx;
                    advance=ready && read_idx<words && (frame%2==0 || t%7>1);
                    if(ready && read_idx<words && encoded!==expected[read_idx])
                        $fatal(1,"encoder frame=%0d idx=%0d got=%h want=%h",frame,read_idx,encoded,expected[read_idx]);
                    if(load && sent==k-1) end_load=t;
                    if(take && put==words-1) end_in=t;
                    sent=sent+load; put=put+take; read_idx=read_idx+advance;
                    @(negedge clk);
                    if(ready!==(end_load>=0 && t-end_load>=lat)) $fatal(1,"ready frame=%0d t=%0d",frame,t);
                    if(rm.queued>peak) peak=rm.queued;
                    if(give) begin
                        if(symbols>=n || symbol!==rm_ref[symbols*8+:8] || final_rm!==(symbols==n-1))
                            $fatal(1,"RM frame=%0d idx=%0d got=%h want=%h",frame,symbols,symbol,rm_ref[symbols*8+:8]);
                        if(final_rm) end_rm=t;
                        symbols=symbols+1;
                    end else if(final_rm!==0) $fatal(1,"RM last");
                    if(valid) begin
                        if(end_rm<0 || got>=k || address!==k-1-got || octet!==decoded[address*8+:8] || last!==(got==k-1))
                            $fatal(1,"RS frame=%0d got=%0d octet=%h",frame,got,octet);
                        if(last) end_rs=t;
                        got=got+1;
                    end else if(last!==0 || (got>0 && got<k)) $fatal(1,"RS output gap");
                    t=t+1;
                end
                load=0; take=0; advance=0;
                if(!pass) begin
                    rst_n=0;
                    repeat(2) @(negedge clk);
                    if(ready!==0 || give!==0 || final_rm!==0 || valid!==0 || last!==0) $fatal(1,"reset");
                    resets=resets+1;
                end else begin
                    if(put!=words || symbols!=n || got!=k || end_rs-end_rm!=rs_lat+1 || end_rm<=end_in)
                        $fatal(1,"incomplete frame %0d, tail %0d",frame,end_rs-end_rm);
                    total=total+words;
                    $display("FRAME %0d %0d %0d %0d %0d %0d %0d",frame,m,peak,end_in,end_rm,end_rs,lat);
                end
            end
        end
        $display("PASS frames=%0d words=%0d resets=%0d",count,total,resets);
        $finish;
    end
endmodule
