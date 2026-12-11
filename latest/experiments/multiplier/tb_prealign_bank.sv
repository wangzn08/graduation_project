// tb_prealign_bank.sv
// 作用：用 KAT 稠密字检查八个 bank 的四相位版本、跨字进位及全宽环乘积。
// 迭代：单元实验；乘积累加和末端折回由测试台完成。
module tb_prealign_bank;
    localparam N=17669, WORDS=139;
    bit clk;
    always #4 clk=~clk;
    bit [7:0] we;
    bit [6:0] wa, ra[8];
    bit [127:0] word_in;
    bit [2:0] previous_top;
    bit [1:0] phase[8];
    wire [127:0] separate[8], compact[8];
    for(genvar b=0;b<8;b++) begin
        prealign_bank s(clk,we[b],wa,ra[b],word_in,previous_top,phase[b],separate[b]);
        prealign_bank #(.PACKED(1)) c(clk,we[b],wa,ra[b],word_in,previous_top,phase[b],compact[b]);
    end
    logic [127:0] operand[WORDS], golden[WORDS], partial[0:2*WORDS];
    logic [15:0] indices[76];
    logic [255:0] shifted;
    logic [127:0] folded;
    logic [130:0] joined;
    int total, file, weight, index, coarse, target;
    initial begin
        file=$fopen("phase_products.txt","r");
        if (!file) $fatal(1,"missing phase fixtures");
        while ($fscanf(file,"%d",weight)==1) begin
            for(int j=0;j<WORDS;j++)
                if ($fscanf(file,"%h",operand[j])!=1) $fatal(1,"operand");
            for(int i=0;i<weight;i++)
                if ($fscanf(file,"%h",indices[i])!=1) $fatal(1,"index");
            for(int j=0;j<WORDS;j++)
                if ($fscanf(file,"%h",golden[j])!=1) $fatal(1,"golden");
            foreach(partial[j]) partial[j]='0;
            for(int j=0;j<WORDS;j++) begin
                @(negedge clk);
                we=8'b1 << (j%8); wa=j/8; word_in=operand[j];
                previous_top=(j==0)?0:operand[j-1][127:125];
            end
            @(negedge clk); we=0;
            for(int i=0;i<weight;i++) begin
                index=indices[i];
                coarse=(index%128) & ~3;
                for(int row=0;row<(WORDS+7)/8;row++) begin
                    for(int b=0;b<8;b++) begin
                        ra[b]=row; phase[b]=index%4;
                    end
                    @(posedge clk); #1;
                    for(int b=0;b<8;b++) begin
                        int j;
                        j=row*8+b;
                        if(j<WORDS) begin
                            joined={operand[j],j==0 ? 3'b0 : operand[j-1][127:125]};
                            if(separate[b] !== joined[3-(index%4)+:128] ||
                               compact[b] !== separate[b]) $fatal(1,"phase read mismatch");
                            target=j+index/128;
                            shifted={128'b0,compact[b]} << coarse;
                            partial[target]^=shifted[127:0];
                            partial[target+1]^=shifted[255:128];
                        end
                    end
                    @(negedge clk);
                end
            end
            for(int j=0;j<WORDS;j++) begin
                folded=partial[j] ^ (partial[j+138] >> 5) ^ (partial[j+139] << 123);
                if(j==WORDS-1) folded &= 128'h1f;
                if(folded !== golden[j]) $fatal(1,"ring product mismatch product=%0d word=%0d",total,j);
            end
            total++;
        end
        if(total!=400) $fatal(1,"fixture count %0d",total);
        $display("PREALIGN BANK PASS: 400 ring products, separate/packed identical, 8 concurrent reads");
        $finish;
    end
endmodule
