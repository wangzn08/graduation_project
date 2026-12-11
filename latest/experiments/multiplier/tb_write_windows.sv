// 作用：逐位按模 17669 从原向量取数，检查八个 bank 的窗口内容、写吞吐及尾部排空。
// 迭代：对照直接移位和写入预对齐，覆盖全部行和偏移、尾字无效位与多次重写。
`timescale 1ns/1ps
module tb_write_windows;
    bit clk, reset=1, write_valid;
    always #4 clk=~clk;
    bit [7:0] word_addr,read_valid;
    bit [127:0] word_in;
    bit [39:0] rows;
    bit [55:0] offsets;
    wire [1023:0] results[2];
    wire [7:0] valid[2],pending[2];
    bit [127:0] original[139];
    int checked,drain;
    for(genvar p=0;p<2;p++) begin
        write_windows_eight #(.PREPARE(p)) dut(.clk,.reset,.write_valid,.word_addr,.word_in,
            .read_valid,.rows,.offsets,.result_valid(valid[p]),.results(results[p]),.pending(pending[p]));
    end
    task automatic check_reads;
        int pos;
        bit [127:0] expected;
        @(posedge clk); #1;
        for(int p=0;p<2;p++) if(valid[p]!==read_valid) $fatal(1,"read valid");
        for(int b=0;b<8;b++) if(read_valid[b]) begin
            for(int k=0;k<128;k++) begin
                pos=((8*int'(rows[b*5+:5])+b)*128+int'(offsets[b*7+:7])+k)%17669;
                expected[k]=original[pos/128][pos%128];
            end
            for(int p=0;p<2;p++) if(results[p][128*b+:128]!==expected)
                $fatal(1,"mode=%0d bank=%0d row=%0d offset=%0d",p,b,rows[5*b+:5],offsets[7*b+:7]);
            checked++;
        end
    endtask
    initial begin
        repeat(3) @(negedge clk);
        reset=0;
        for(int trial=0;trial<3;trial++) begin
            for(int w=0;w<139;w++) begin
                @(negedge clk);
                if(trial==2 && (w%11)==3) begin write_valid=0; @(negedge clk); end
                original[w]={$urandom,$urandom,$urandom,$urandom};
                word_in=original[w]; word_addr=w; write_valid=1;
            end
            @(negedge clk); write_valid=0;
            if(pending[0]!==0) $fatal(1,"reference drain");
            drain=0;
            while(pending[1]!==0 && drain<12) begin @(negedge clk); drain++; end
            if(drain!=9 || pending[1]!==0) $fatal(1,"drain=%0d",drain);
            for(int r=0;r<18;r++) for(int s=0;s<128;s++) begin
                read_valid='1;
                for(int b=0;b<8;b++) begin
                    rows[5*b+:5]=(r+3*b)%(b<3 ? 18 : 17);
                    offsets[7*b+:7]=(s+11*b)%128;
                end
                check_reads();
                @(negedge clk);
            end
            read_valid=8'h55; check_reads(); @(negedge clk);
            read_valid=0; check_reads();
        end
        $display("WINDOW PASS vectors=3 checks=%0d full_rate_words=139 prepared_drain=%0d",checked,drain);
        $finish;
    end
endmodule
