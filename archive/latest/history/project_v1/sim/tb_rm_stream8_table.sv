`timescale 1ns/1ps
module tb_rm_stream8_table;
    logic clk=0,rst_n=0,start=0;
    logic [127:0] words[0:2];
    wire [7:0] symbol;
    wire busy,done;
    wire [127:0] unused[0:2];
    int cases=0;
    logic burst_active=0;
    logic [7:0] burst_expected[0:63];
    int burst_received=0;
    time burst_launch;
`ifdef HQC_DECODE_RM_PEAK_PIPE
    localparam int RM_CYCLES=24;
    localparam bit CHECK_TIES=1;
`elsif HQC_DECODE_RM_PEAK_RANK
    localparam int RM_CYCLES=23;
    localparam bit CHECK_TIES=1;
`else
    localparam int RM_CYCLES=23;
    localparam bit CHECK_TIES=0;
`endif
    always #5 clk=~clk;
    always @(negedge clk) if(burst_active && done) begin
        if(burst_received>=64 || symbol!==burst_expected[burst_received])
            $fatal(1,"RM burst output order/value mismatch frame=%0d",burst_received);
        burst_received++;
    end
    wire ready;
    assign busy=!ready;
`ifdef HQC_DECODE_PREFIX_OVERLAY_TEST
    wire [31:0] shared_prefix_address;
    wire [63:0] shared_prefix_coefficient;
    wire shared_prefix_enable,shared_prefix_real;
    hqc_recovery_schedule #(.SHARE_PREFIX_ROM(1)) u_overlay(
        .clk,.rst_n,.recover_owner(1'b0),.num_issue(1'b0),.num_address(7'd0),
        .rem_address(6'd0),.quot_address(10'd0),.num_word(),.rem_word(),.quot_word(),
`ifdef HQC_DECODE_OVERLAY_REMAINDER
        .num_read_phase(1'b0),.rem_issue(1'b0),
`ifdef HQC_DECODE_OVERLAY_EARLY_READ
        .recovery_early_address(9'd0),
`endif
`endif
        .shared_prefix_address,.shared_prefix_enable,.shared_prefix_real,.shared_prefix_coefficient
    );
    hqc_rm_stream8_table #(.SHARE_PREFIX_ROM(1)) dut(
        .shared_prefix_address,.shared_prefix_enable,.shared_prefix_real,.shared_prefix_coefficient,
`else
    hqc_rm_stream8_table dut(
`endif
        .clk,.rst_n,.init(1'b0),.start,.rm_word_in(words),.ready,.symbol_out(symbol),.done);
`ifdef HQC_DECODE_RM_PAIR_PEAK
    logic signed [7:0] peak_a,peak_b;
    wire [9:0] peak;
    hqc_rm_pair_peak peak_dut(.a(peak_a),.b(peak_b),.peak);
    initial begin
        int sum,difference,sum_abs,difference_abs;
        logic [9:0] expected;
        for(int a=-96;a<=96;a++) for(int b=-96;b<=96;b++) begin
            peak_a=8'(a); peak_b=8'(b);
            sum=a+b; difference=a-b;
            sum_abs=sum<0 ? -sum:sum;
            difference_abs=difference<0 ? -difference:difference;
            expected=difference_abs>sum_abs ? {8'(difference_abs),difference>0,1'b1}:
                {8'(sum_abs),sum>0,1'b0};
            #1;
            if(peak!==expected) $fatal(1,"RM pair peak mismatch a=%0d b=%0d",a,b);
        end
        $display("RM PAIR PEAK: 37249 exact pairs PASSED");
    end
`endif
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
        while(!ready) @(negedge clk);
        start=1;
        @(negedge clk); start=0; ticks=0;
        // Change the source immediately: all 384 input bits must be consumed.
        for(int i=0;i<3;i++) words[i]='x;
        while(!done && ticks<80) begin @(negedge clk); ticks++; end
        if(!done || symbol!==expected || ticks!=RM_CYCLES)
            $fatal(1,"modular RM case=%0d got=%h expected=%h ticks=%0d",cases,symbol,expected,ticks);
        cases++;
        @(negedge clk);
    endtask
    task automatic check_tie(input logic [7:0] lower, upper);
        int changed;
        changed=0;
        for(int j=0;j<3;j++) for(int b=0;b<128;b++) begin
            logic a,z;
            a=lower[7] ^ ^(lower[6:0] & 7'(b));
            z=upper[7] ^ ^(upper[6:0] & 7'(b));
            words[j][b]=a;
            if(a!=z && changed<96) begin words[j][b]=z; changed++; end
        end
        if(changed!=96 || reference_symbol()!==lower) $fatal(1,"Invalid RM tie fixture");
        check();
    endtask
    initial begin
        repeat(4) @(negedge clk); rst_n=1;
        if(CHECK_TIES) begin
            check_tie(8'h01,8'h02);
            check_tie(8'h81,8'h02);
            check_tie(8'h87,8'h08);
            check_tie(8'h08,8'h7f);
            $display("RM PEAK TIES: 4 directed cases PASSED");
        end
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
        burst_active=1;
        for(int frame=0;frame<64;frame++) begin
            if(frame%7==0) repeat(17) @(negedge clk);
            while(!ready) @(negedge clk);
            if(frame%7!=0 && $time-burst_launch!=160ns)
                $fatal(1,"RM burst launch interval changed at frame=%0d",frame);
            burst_launch=$time;
            for(int j=0;j<3;j++) words[j]={$random,$random,$random,$random};
            burst_expected[frame]=reference_symbol(); start=1;
            @(negedge clk); start=0;
        end
        while(burst_received!=64) @(negedge clk);
        burst_active=0;
        for(int abort_at=0;abort_at<RM_CYCLES;abort_at++) begin
            for(int j=0;j<3;j++) words[j]=0;
            while(!ready) @(negedge clk);
            start=1;
            @(negedge clk); start=0;
            repeat(abort_at) @(negedge clk);
            rst_n=0; @(negedge clk); rst_n=1; @(negedge clk);
            if(!ready || done) $fatal(1,"RM reset abort failed");
            for(int j=0;j<3;j++) words[j]=0;
            check();
        end
        $display("RM STREAM8 TABLE: %0d cases PASSED; reset positions=%0d",cases,RM_CYCLES);
        $display("RM STREAM8 TABLE BURST: 64 ordered frames including idle gaps PASSED");
        $finish;
    end
    initial begin #100000000; $fatal(1,"RM test timeout"); end
endmodule
