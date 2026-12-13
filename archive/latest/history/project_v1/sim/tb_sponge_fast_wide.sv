`timescale 1ns/1ps
module tb_sponge_fast_wide;
    import hqc_kem_pkg::*;
    localparam int LENGTHS[12]='{1,8,9,16,17,128,129,135,136,137,144,2209};
    logic clk=0,rst_n=0,start=0;
    logic [15:0] length;
    logic [63:0] message[4];
    logic [7:0] captured[2][2209];
    int input_word[2],output_byte[2],cycle,done_count[2];
    always #4 clk=~clk;

    for (genvar wide=0;wide<2;wide++) begin : g
        wire [63:0] lo,hi;
        wire ready,valid,two,done;
        wire take=(cycle+wide)%7!=2;
        hqc_sponge_fast #(.WIDE_SQUEEZE(wide!=0),
`ifdef HQC_TEST_PAIR_ROUNDS
                          .PAIR_ROUNDS(wide!=0)
`else
                          .PAIR_ROUNDS(0)
`endif
        ) dut (
            .clk,.rst_n,.start,.domain(X_SHAKE),.msg_len_bytes(16'd32),
            .sq_len_bytes(length),.sq_continuous(1'b0),.sq_stop(1'b0),
            .msg_data(message[input_word[wide]%4]),.msg_keep(8'hff),
            .msg_valid(input_word[wide]<4),.msg_last(input_word[wide]==3),.msg_ready(ready),
            .sq_data(lo),.sq_data_hi(hi),.sq_valid(valid),.sq_two(two),
            .sq_ready(take),.busy(),.done
        );
        always @(posedge clk) if (rst_n) begin
            if (ready && input_word[wide]<4) input_word[wide]<=input_word[wide]+1;
            if (valid && take) begin
                if (output_byte[wide]>=length || (two && (wide==0 || output_byte[wide]+16>length)))
                    $fatal(1,"Invalid squeeze beat at byte %0d",output_byte[wide]);
                for (int b=0;b<(two ? 16 : 8) && output_byte[wide]<length;b++) begin
                    captured[wide][output_byte[wide]]=b<8 ? lo[8*b+:8] : hi[8*(b-8)+:8];
                    output_byte[wide]++;
                end
            end
            if (done) done_count[wide]++;
        end
    end
    always @(negedge clk) cycle++;
    initial begin
        cycle=0;
        repeat (3) @(negedge clk);
        rst_n=1;
        for (int trial=0;trial<12;trial++) begin
            length=16'(LENGTHS[trial]);
            for (int i=0;i<4;i++) message[i]=64'hd3c79281fa6514e0 ^ 64'(trial*4+i);
            foreach (input_word[i]) begin
                input_word[i]=0; output_byte[i]=0; done_count[i]=0;
            end
            start=1;
            @(negedge clk);
            start=0;
            wait (done_count[0]==1 && done_count[1]==1);
            @(negedge clk);
            if (output_byte[0]!=length || output_byte[1]!=length)
                $fatal(1,"Squeeze length mismatch at length %0d",length);
            for (int i=0;i<length;i++)
                if (captured[0][i] !== captured[1][i] || $isunknown(captured[1][i]))
                    $fatal(1,"Wide SHAKE mismatch at length %0d byte %0d",length,i);
        end
        $display("SPONGE WIDE: 12/12 PASSED");
        $finish;
    end
    initial #100000 $fatal(1,"Wide sponge watchdog");
endmodule
