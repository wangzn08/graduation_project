    // 作用：在装入时按 512 位步距构造相邻块，点积时按四个位置独立寻址。
    // 迭代：环尾五位与开头拼接，最后一个窗口超出有效移位范围的字补零。
    reg [511:0] head;
    reg [4:0] seam;
    reg [895:0] history;
    wire [127:0] load_word=loaded<WORDS-1 ? raw :
        {head[122:0],loaded==WORDS-1 ? raw[4:0] : seam};
    wire [1023:0] span={load_word,history};
    always @(posedge clk) if(write_input) begin
        history<=span[1023:128];
        if(loaded<4) head<={raw,head[511:128]};
        else if(loaded>=WORDS-1) begin
            seam<=head[127:123];
            head<={128'b0,head[511:128]};
        end
    end
    wire [W-1:0] aligned[0:TAPS-1];
    genvar i;
    for(i=0;i<TAPS;i=i+1) begin : g_lane
        (* ram_style="distributed" *) reg [14:0] positions[0:(MAX_W+TAPS-1)/TAPS-1];
        (* ram_style="distributed" *) reg [1023:0] windows[0:BLOCKS-1];
        reg [14:0] exponent,pos;
        wire [15:0] difference=(block_num*W)-exponent;
        reg [1023:0] window;
        reg [8:0] shift;
        reg [W+14:0] coarse;
        reg [3:0] fine;
        reg [2:0] active;
        reg [W-1:0] selected;
        assign aligned[i]=selected;
        always @(posedge clk) begin
            if(index_we && index_address%TAPS==i) positions[index_address/TAPS]<=index_data;
            if(write_input && loaded>=7 && loaded[1:0]==3)
                windows[loaded[7:2]-1'b1]<=span;
            exponent<=positions[next_group];
            pos<=difference[15] ? difference+N : difference;
            window<=windows[pos[14:9]];
            shift<=pos[8:0];
            coarse<=window>>{shift[8:4],4'b0};
            fine<=shift[3:0];
            active<={active[1:0],tap+i<count};
            selected<=active[2] ? coarse>>fine : 0;
        end
    end
