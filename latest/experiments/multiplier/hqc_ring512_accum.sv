// 作用：用二倍频 512 位流水线将每个部分积直接异或到 17669 位环内的分布式 RAM。
// 迭代：以固定 251 位重排替代双长乘积存储；第 34 行的越界部分独立累加到环首。
module hqc_ring512_accum(
    input wire clk,clk_fast,rst_n,clear_sum,input_valid,fold,
    input wire [4:0] tile,input wire [5:0] wide_dest,input wire [9:0] displacement,
    input wire [1023:0] current,input wire [7:0] fold_word,output reg [127:0] reduced
);
    reg epoch,seen;
    always @(posedge clk or negedge rst_n)
        if(!rst_n) epoch<=0; else epoch<=~epoch;
    always @(posedge clk_fast or negedge rst_n)
        if(!rst_n) seen<=0; else seen<=epoch;
    reg phase_q,issue_q,clear_q,fold_q;
    reg [1023:0] bus_q;
    reg [4:0] tile_q;
    reg [5:0] dest_q;
    reg [9:0] shift_q;
    reg [7:0] fold0,fold1,fold2;
    always @(posedge clk_fast) begin
        phase_q<=epoch!=seen; issue_q<=input_valid && rst_n; bus_q<=current;
        tile_q<=tile; dest_q<=wide_dest; shift_q<=displacement;
        clear_q<=clear_sum; fold_q<=fold;
        fold0<=fold_word; fold1<=fold0; fold2<=fold1;
    end
    wire [511:0] half_raw=phase_q ? bus_q[511:0] : bus_q[1023:512];
    wire [511:0] half_data=tile_q!=17 ? half_raw :
        phase_q ? {251'b0,bus_q[260:0]} : 512'b0;
    reg [511:0] hi,lo,previous;
    reg [8:0] shift;
    reg [6:0] linear_row;
    reg v0,v1,v2;
    reg [542:0] middle;
    reg [4:0] fine;
    reg [511:0] addend;
    reg wrap1,wrap2,tail1,tail2;
    reg [5:0] low_row,upper_row;
    wire [1023:0] moved={hi,lo} << {shift[8:5],5'b0};
    wire [6:0] wrapped_low=linear_row-7'd34;
    wire [6:0] wrapped_high=linear_row-7'd35;
    always @(posedge clk_fast) begin
        previous<=half_data; hi<=half_data;
        lo<=phase_q && tile_q==0 ? 0 : previous;
        linear_row<={dest_q,!phase_q}+shift_q[9];
        shift<=shift_q[8:0]; v0<=rst_n && issue_q;
        middle<=moved[1023:481]; fine<=shift[4:0]; v1<=rst_n && v0;
        wrap1<=linear_row>=35; tail1<=linear_row==34;
        low_row<=linear_row>=35 ? wrapped_low[5:0] : linear_row[5:0];
        upper_row<=linear_row>=35 ? wrapped_high[5:0] : linear_row[5:0];
        addend<=(middle << fine) >> 31; v2<=rst_n && v1;
        wrap2<=wrap1; tail2<=tail1;
    end
    reg [5:0] clear_row;
    wire clearing=clear_q && clear_row<35;
    always @(posedge clk_fast) begin
        if(!rst_n || !clear_q) clear_row<=0;
        else if(clearing) clear_row<=clear_row+1'b1;
    end
    reg [250:0] head;
    always @(posedge clk_fast)
        if(clear_q) head<=0;
        else if(v2 && tail2) head<=head^addend[511:261];
    wire [511:0] physical=wrap2 ? {addend[260:0],addend[511:261]} : addend;
    wire [511:0] picked;
    // Columns 0..250 and 251..511 use distinct physical rows after ring reduction.
    for(genvar g=0;g<2;g++) begin : g_columns
        localparam BASE=g==0 ? 0 : 251, WIDTH=g==0 ? 251 : 261;
        reg [5:0] write_row;
        reg [WIDTH-1:0] old,forwarded;
        reg bypass;
        wire [5:0] update_row=g==0 ? low_row : upper_row;
        wire [5:0] read_row=fold_q ? fold1[7:2] : update_row;
        wire [WIDTH-1:0] sum=(bypass ? forwarded : old)^physical[BASE+:WIDTH];
        wire [5:0] dest=clearing ? clear_row : write_row;
        (* ram_style="distributed" *) reg [WIDTH-1:0] mem[0:34];
        always @(posedge clk_fast) begin
            old<=mem[read_row]; write_row<=update_row;
            bypass<=v2 && write_row==update_row;
            forwarded<=sum;
            if(clearing || (v2 && write_row<35)) mem[dest]<=clearing ? 0 : sum;
        end
        assign picked[BASE+:WIDTH]=old;
    end
    wire [127:0] head_word=fold2==0 ? head[127:0] :
        fold2==1 ? {5'b0,head[250:128]} : 0;
    always @(posedge clk_fast)
        reduced<=picked[fold2[1:0]*128+:128]^head_word;
endmodule
