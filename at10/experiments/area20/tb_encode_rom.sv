// 作用：把同步 ROM 编码器逐拍对照工程原有的 HQC v5.1 组合编码器。
// 迭代：低 LUT 版本覆盖全部单字节取值、消息基向量、分段写入及输出反压。
module tb_encode_rom;
    bit clk, start, rst_n, in_last, in_valid, out_ready;
    bit [127:0] in_word;
    bit [15:0] in_keep;
    wire [127:0] data [0:1];
    wire [15:0] keep [0:1];
    wire [1:0] valid, last, ready, busy, done;
    always #5 clk = !clk;
    hqc_codec_encode_only #(.HQC51(1)) candidate(
        .clk,.rst_n,.start,.in_word,.in_keep,.in_last,.in_valid,.out_ready,
        .out_word(data[0]),.out_keep(keep[0]),.out_valid(valid[0]),.out_last(last[0]),
        .in_ready(ready[0]),.busy(busy[0]),.done(done[0]));
    encoder_reference #(.HQC51(1)) reference(
        .clk,.rst_n,.start,.in_word,.in_keep,.in_last,.in_valid,.out_ready,
        .out_word(data[1]),.out_keep(keep[1]),.out_valid(valid[1]),.out_last(last[1]),
        .in_ready(ready[1]),.busy(busy[1]),.done(done[1]));
    int accepted;
    always @(posedge clk) if (rst_n) begin
        if ({valid[0],last[0],ready[0],busy[0],done[0]} !==
            {valid[1],last[1],ready[1],busy[1],done[1]}) $fatal(1,"control mismatch");
        if(valid[1] && ({data[0],keep[0]} !== {data[1],keep[1]} || $isunknown(data[0])))
            $fatal(1,"encoded word mismatch at transfer %0d",accepted);
        if(start) accepted=0;
        else if(valid[0] && out_ready) accepted++;
    end
    initial begin
        repeat(3) @(negedge clk);
        rst_n=1;
        for(int test_id=0;test_id<384;test_id++) begin
            start=1;
            @(negedge clk); start=0;
            in_word=test_id<256 ? {16{test_id[7:0]}} : (128'd1<<(test_id-256));
            in_valid=1;
            in_keep=test_id%2 ? 16'hffff : 16'hff00;
            in_last=test_id%2;
            @(negedge clk);
            if(!in_last) begin
                in_keep=16'h00ff;
                in_word[127:64]=~in_word[127:64];
                in_last=1;
                @(negedge clk);
            end
            in_valid=0;
            for(int t=0;t<360 && !done[0];t++) begin
                out_ready=(t+test_id)%5!=0 && (t+test_id)%7!=0;
                @(negedge clk);
            end
            if(!done[0] || accepted!=139) $fatal(1,"incomplete codeword");
            @(negedge clk);
        end
        $display("ENCODE ROM PASS cases=384");
        $finish;
    end
endmodule
