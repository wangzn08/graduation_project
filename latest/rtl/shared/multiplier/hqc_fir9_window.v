// 作用：为稀疏 FIR 准备环形输入；九个 64 位存储体每拍可提供一个 512 位非对齐窗口。
// 迭代：初版，采用 9 路交错存储、连续装载和环首补位，供二抽头共享装载电路。
module hqc_fir9_loader(input wire clk,rst_n,start,
    output wire [7:0] src_re,output wire [47:0] src_row,
    input wire [1023:0] src_data,input wire [7:0] src_valid,
    output reg write_pair,output reg [127:0] pair_data,
    output reg [3:0] column,output reg [4:0] bank_row,output reg ready);
    reg issuing;
    reg [7:0] word_id,ids[0:2];
    reg [2:0] pending;
    assign src_re=issuing ? (8'd1<<word_id[2:0]) : 0;
    assign src_row={8{1'b0,word_id[7:3]}};
    wire [127:0] raw=src_data[(7-ids[2][2:0])*128+:128];
    reg [511:0] head, extension;
    reg [2:0] append_left;
    always @(posedge clk) begin
        ids[0]<=word_id;ids[1]<=ids[0];ids[2]<=ids[1];
        pending<=rst_n ? {pending[1:0],issuing} : 0;
        ready<=rst_n && append_left==1;
        write_pair<=rst_n && (pending[2] || append_left!=0);
        if(issuing) begin word_id<=word_id+1'b1; if(word_id==138) issuing<=0;end
        if(pending[2]) begin
            if(ids[2]<4) head[ids[2][1:0]*128+:128]<=raw;
            pair_data<=ids[2]==138 ? {head[122:0],raw[4:0]} : raw;
            if(ids[2]==138) begin extension<=head>>123;append_left<=4;end
        end else if(append_left!=0) begin
            pair_data<=extension[127:0];extension<=extension>>128;append_left<=append_left-1'b1;
        end
        if(write_pair) begin
            column<=column>=7 ? column-7 : column+2;
            if(column>=7) bank_row<=bank_row+1'b1;
        end
        if(!rst_n) begin issuing<=0;append_left<=0;end
        else if(start) begin issuing<=1;word_id<=0;column<=0;bank_row<=0;append_left<=0;end
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n && pending[2] && !src_valid[ids[2][2:0]]) $fatal(1,"missing FIR9 input word");
    // synthesis translate_on
endmodule

// 作用：单个抽头的九体缓存，地址为 64 位段号除以九的商和余数。
// 迭代：首版分级完成寻址、存储读取、段重排和 0 至 63 位细移位。
module hqc_fir9_tap #(parameter TRIPLE=0)(input wire clk,write_pair,input wire [191:0] pair_data,
    input wire [3:0] column,input wire [4:0] bank_row,input wire [14:0] position,
    output reg [511:0] aligned);
    (* rom_style="distributed" *) reg [8:0] divmod9[0:511];
    integer k;
    initial for(k=0;k<512;k=k+1) divmod9[k]=((k/9)<<4)|(k%9);
    reg [8:0] location;
    reg [3:0] first_digit;
    reg [5:0] fine0,fine1,fine2;
    wire [575:0] physical;
    genvar b;
    generate for(b=0;b<9;b=b+1) begin : g_digit
        (* ram_style="distributed" *) reg [63:0] ram[0:31];
        wire low=column==b, high=column==(b+8)%9;
        wire [4:0] wa=bank_row+((b==0) && high);
        wire [4:0] ra=location[8:4]+(b<location[3:0]);
        reg [63:0] data;
        always @(posedge clk) begin
            if(TRIPLE) begin
                if(write_pair && column==3*(b/3)) ram[bank_row]<=pair_data[(b%3)*64+:64];
            end else if(write_pair && (low || high)) ram[wa]<=low ? pair_data[63:0] : pair_data[127:64];
            data<=ram[ra];
        end
        assign physical[64*b+:64]=data;
    end endgenerate
    reg [575:0] ordered;
    always @(posedge clk) begin
        location<=divmod9[position[14:6]];
        fine0<=position[5:0];
        first_digit<=location[3:0];fine1<=fine0;
        ordered<={physical,physical}>>{first_digit,6'd0};fine2<=fine1;
        aligned<=ordered>>fine2;
    end
endmodule
// 作用：每拍装入三个连续 64 位段；对应的三个 bank 共用写地址且各自有固定数据线。
// 迭代：替换逐个 128 位字装载，读端严格屏蔽末字后的共享 RAM 地址。
module hqc_fir9_triple_loader(input wire clk,rst_n,start,
    output wire [7:0] src_re,output wire [47:0] src_row,
    input wire [1023:0] src_data,input wire [7:0] src_valid,
    output reg writing,output reg [191:0] data,
    output reg [3:0] column,output reg [4:0] bank_row,output reg ready);
    reg [6:0] request_id, ids[0:2];
    reg [8:0] first, offsets[0:2];
    reg [2:0] pending;
    reg issuing;
    wire [7:0] lo=first[8:1], hi=lo+1'b1;
    wire [1023:0] physical;
    genvar b;
    generate for(b=0;b<8;b=b+1) begin : g_read
        assign src_re[b]=issuing && (lo[2:0]==b || (hi[2:0]==b && hi<=138));
        assign src_row[(7-b)*6+:6]=lo[2:0]==b ? {1'b0,lo[7:3]} : {1'b0,hi[7:3]};
        assign physical[128*b+:128]=src_data[(7-b)*128+:128];
    end endgenerate
    wire [191:0] sample={physical,physical}>>{offsets[2][3:0],6'b0};
    reg [575:0] head;
    reg [383:0] extension;
    reg [1:0] extra;
    reg [7:0] valid0,valid1,expected;
    always @(posedge clk) begin
        valid0<=src_re;valid1<=valid0;expected<=valid1;
        ids[0]<=request_id;ids[1]<=ids[0];ids[2]<=ids[1];
        offsets[0]<=first;offsets[1]<=offsets[0];offsets[2]<=offsets[1];
        pending<=rst_n ? {pending[1:0],issuing} : 0;
        writing<=rst_n && (pending[2] || extra!=0);
        ready<=rst_n && extra==1;
        if(issuing) begin
            first<=first+3;request_id<=request_id+1'b1;
            if(request_id==92) issuing<=0;
        end
        if(pending[2]) begin
            if(ids[2]<3) head[ids[2]*192+:192]<=sample;
            data<=ids[2]==92 ? {head[186:0],sample[4:0]} : sample;
            if(ids[2]==92) begin extension<=head>>187;extra<=2;end
        end else if(extra!=0) begin
            data<=extension[191:0];extension<=extension>>192;extra<=extra-1'b1;
        end
        if(writing) begin
            column<=column==6 ? 0 : column+3;
            if(column==6) bank_row<=bank_row+1'b1;
        end
        if(!rst_n) begin issuing<=0;extra<=0;end
        else if(start) begin issuing<=1;request_id<=0;first<=0;column<=0;bank_row<=0;extra<=0;end
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n && pending[2] && (src_valid & expected)!==expected)
        $fatal(1,"missing FIR9 triple input beat");
    // synthesis translate_on
endmodule
