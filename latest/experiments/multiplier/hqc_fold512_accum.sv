// 作用：每个主时钟周期在同源二倍频时钟上依次计算两个 512 位块，累加后按环长折回。
// 迭代：宽字乘法器的半宽流水替代方案；尾部的第 36 个半块同时完成自然进位排空。
module hqc_fold512_accum(
    input wire clk,clk_fast,rst_n,clear_sum,input_valid,fold,
    input wire [4:0] tile,input wire [5:0] wide_dest,input wire [9:0] displacement,
    input wire [1023:0] current,input wire [7:0] fold_word,output wire [127:0] reduced
);
    reg epoch,seen_epoch;
    always @(posedge clk or negedge rst_n)
        if(!rst_n) epoch<=0; else epoch<=~epoch;
    wire first_half=epoch!=seen_epoch;
    wire [511:0] half_word=first_half ? current[511:0] : current[1023:512];
    reg [511:0] previous,lo,hi;
    reg [8:0] shift;
    reg [6:0] addr0,addr1,addr2;
    reg valid0,valid1,valid2;
    reg [542:0] mid;
    reg [4:0] fine;
    reg [511:0] addend;
    wire [1023:0] coarse_bits={hi,lo} << {shift[8:5],5'b0};
    reg [69:0] initialized;
    always @(posedge clk_fast or negedge rst_n)
        if(!rst_n) seen_epoch<=0; else seen_epoch<=epoch;
    always @(posedge clk_fast) begin
        previous<=half_word;
        hi<=half_word;
        lo<=tile==0 && first_half ? 0 : previous;
        addr0<={wide_dest,!first_half}+displacement[9];
        shift<=displacement[8:0];
        valid0<=rst_n && input_valid;
        mid<=coarse_bits[1023:481];
        fine<=shift[4:0];
        addr1<=addr0;
        valid1<=rst_n && valid0;
        addend<=(mid << fine) >> 31;
        addr2<=addr1;
        valid2<=rst_n && valid1;
        if(!rst_n || clear_sum) initialized<=0;
        else if(valid2) initialized[addr2]<=1;
    end
    wire [8:0] high_word={1'b0,fold_word}+9'd138;
    wire [8:0] next_word=high_word+1'b1;
    wire [127:0] part[4];
    for(genvar b=0;b<4;b++) begin : g_bank
        (* ram_style="distributed" *) reg [127:0] mem[0:69];
        wire [6:0] fold_row=b==high_word[1:0] ? high_word[8:2] :
            b==next_word[1:0] ? next_word[8:2] : {1'b0,fold_word[7:2]};
        wire [6:0] read_row=fold ? fold_row : addr2;
        wire [127:0] old=initialized[read_row] ? mem[read_row] : 0;
        always @(posedge clk_fast) if(rst_n && valid2) mem[addr2]<=old^addend[b*128+:128];
        assign part[b]=old;
    end
    assign reduced=part[fold_word[1:0]]^(part[high_word[1:0]]>>5)^(part[next_word[1:0]]<<123);
endmodule
