// 作用：从顺序输入的 HQC-1 稠密字生成循环窗口，比较写侧预对齐与读侧移位。
// 迭代：单向量、单写时钟实验；利用每个 bank 两个原始字地址之间的八拍写八个相位。
module write_windows #(parameter BANK=0, PREPARE=1)(
    input wire clk, reset, write_valid, input wire [7:0] word_addr,
    input wire [127:0] word_in, input wire read_valid, input wire [4:0] row,
    input wire [6:0] offset, output reg result_valid, output wire [127:0] result,
    output wire pending
);
    reg [127:0] previous, first_word, second_word;
    always @(posedge clk) if(write_valid) begin
        previous <= word_in;
        if(word_addr==0) first_word <= word_in;
        if(word_addr==1) second_word <= word_in;
    end
    wire [7:0] base_word = word_addr-1'b1;
    wire regular = write_valid && word_addr!=0 && base_word[2:0]==BANK;
    wire final_word = write_valid && word_addr==138;
    // Base 130 is captured at word 131. Let it finish phase 7 before base 138.
    reg tail_due;
    always @(posedge clk) tail_due <= !reset && final_word;
    wire tail_capture = BANK==2 && (PREPARE ? tail_due : final_word);
    wire capture = regular || tail_capture;
    wire [4:0] capture_row = tail_capture ? 5'd17 : base_word[7:3];
    wire [254:0] pair_bits;
    if(BANK==1) assign pair_bits = final_word ?
        {first_word[121:0],word_in[4:0],previous} : {word_in[126:0],previous};
    else if(BANK==2) assign pair_bits = tail_capture ?
        {second_word[121:0],first_word,(PREPARE ? previous[4:0] : word_in[4:0])} : {word_in[126:0],previous};
    else assign pair_bits = {word_in[126:0],previous};

    always @(posedge clk) result_valid <= !reset && read_valid;
    if(PREPARE) begin : g_prepared
        // The previous row's phase 7 can be written on the same edge as a new capture.
        reg [254:0] window_bits;
        reg [4:0] write_row;
        reg [2:0] phase;
        reg active;
        (* ram_style="block" *) reg [142:0] mem[0:143];
        reg [142:0] fetched;
        reg [3:0] fine;
        always @(posedge clk) begin
            if(active && !reset) mem[{write_row,phase}] <= window_bits[142:0];
            if(reset) active <= 0;
            else if(capture) begin
                window_bits <= pair_bits;
                write_row <= capture_row;
                phase <= 0;
                active <= 1;
            end else if(active) begin
                window_bits <= window_bits >> 16;
                phase <= phase+1'b1;
                if(phase==7) active <= 0;
            end
            if(read_valid) begin
                fetched <= mem[{row,offset[6:4]}];
                fine <= offset[3:0];
            end
        end
        assign result = fetched >> fine;
        assign pending = active || tail_capture;
    end else begin : g_reference
        (* ram_style="block" *) reg [254:0] mem[0:17];
        reg [254:0] fetched;
        reg [6:0] fine;
        always @(posedge clk) begin
            if(!reset && capture) mem[capture_row] <= pair_bits;
            if(read_valid) begin fetched <= mem[row]; fine <= offset; end
        end
        assign result = fetched >> fine;
        assign pending = 0;
    end
endmodule

// 八个 bank 独立读，共享原始输入流；用于统计写侧共享逻辑和八路总成本。
module write_windows_eight #(parameter PREPARE=1)(
    input wire clk, reset, write_valid, input wire [7:0] word_addr,
    input wire [127:0] word_in, input wire [7:0] read_valid, input wire [39:0] rows,
    input wire [55:0] offsets, output wire [7:0] result_valid,
    output wire [1023:0] results, output wire [7:0] pending
);
    for(genvar b=0;b<8;b++) begin : g
        write_windows #(.BANK(b),.PREPARE(PREPARE)) bank(.clk,.reset,.write_valid,.word_addr,
            .word_in,.read_valid(read_valid[b]),.row(rows[5*b+:5]),.offset(offsets[7*b+:7]),
            .result_valid(result_valid[b]),.result(results[128*b+:128]),.pending(pending[b]));
    end
endmodule
