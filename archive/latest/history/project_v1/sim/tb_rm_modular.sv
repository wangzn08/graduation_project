`timescale 1ns/1ps
module tb_rm_modular;
    logic clk=0,rst_n=0,start=0;
    logic [127:0] words[0:2];
    wire [7:0] symbol;
    wire busy,done;
    wire [127:0] unused[0:2];
    int cases=0;
    always #5 clk=~clk;
`ifdef HQC_RM_PAIRCARRY
    hqc_rm_paircarry dut(.clk,.rst_n,.start,.decode(1'b1),.symbol_in(8'd0),
`else
    hqc_rm_modular dut(.clk,.rst_n,.start,.decode(1'b1),.symbol_in(8'd0),
`endif
        .rm_word_in(words),.rm_word_out(unused),.symbol_out(symbol),.busy,.done);
    function automatic [7:0] reference_symbol();
        int a[0:127],b[0:127],best,index;
        for(int i=0;i<128;i++) a[i]=int'(words[0][i])+int'(words[1][i])+int'(words[2][i]);
        for(int s=0;s<7;s++) begin
            for(int i=0;i<64;i++) begin b[i]=a[2*i]+a[2*i+1]; b[i+64]=a[2*i]-a[2*i+1]; end
            for(int i=0;i<128;i++) a[i]=b[i];
        end
        a[0]-=192; best=-1; index=0;
        for(int i=0;i<128;i++) if((a[i]<0 ? -a[i]:a[i])>best) begin
            best=a[i]<0 ? -a[i]:a[i]; index=i;
        end
        return {a[index]>0,7'(index)};
    endfunction
    task automatic check;
        logic [7:0] expected;
        int ticks;
        expected=reference_symbol();
        @(negedge clk); start=1;
        @(negedge clk); start=0; ticks=0;
        // Change the source immediately: all 384 input bits must be consumed.
        for(int i=0;i<3;i++) words[i]='x;
        while(!done && ticks<30) begin @(negedge clk); ticks++; end
        if(!done || symbol!==expected || ticks!=12)
            $fatal(1,"modular RM case=%0d got=%h expected=%h ticks=%0d",cases,symbol,expected,ticks);
        cases++;
        @(negedge clk);
    endtask
    initial begin
        repeat(4) @(negedge clk); rst_n=1;
        for(int pattern=0;pattern<8;pattern++) begin
            for(int j=0;j<3;j++) words[j]={128{1'(pattern>>j)}};
            check();
        end
        for(int bitpos=0;bitpos<384;bitpos++) begin
            for(int j=0;j<3;j++) words[j]=0;
            words[bitpos/128][bitpos%128]=1; check();
            for(int j=0;j<3;j++) words[j]='1;
            words[bitpos/128][bitpos%128]=0; check();
        end
        for(int frame=0;frame<100000;frame++) begin
            for(int j=0;j<3;j++) words[j]={$random,$random,$random,$random};
            check();
        end
        for(int abort_at=0;abort_at<12;abort_at++) begin
            for(int j=0;j<3;j++) words[j]=0;
            @(negedge clk); start=1;
            @(negedge clk); start=0;
            repeat(abort_at) @(negedge clk);
            rst_n=0; @(negedge clk); rst_n=1; @(negedge clk);
            if(busy || done) $fatal(1,"RM reset abort failed");
            for(int j=0;j<3;j++) words[j]=0;
            check();
        end
        $display("RM MODULAR: %0d cases PASSED; reset positions=12",cases);
        $finish;
    end
    initial begin #30000000; $fatal(1,"RM test timeout"); end
endmodule
