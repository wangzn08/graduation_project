// 第三十五轮流式版：逐项检查原始随机字、数学映射、候选在途数量和预清表数量。
integer issued_total, written_total, pruned;
reg [15:0] reference_queue[0:15];
reg [47:0] exact_product;
always @(posedge clk) begin
    if(!rst_n || start) begin
        issued_total=0;
        written_total=0;
        pruned=0;
    end else if(trial>=0 && trial<trials) begin
        if(dut.prune) pruned=pruned+1;
        if(enc && (dut.wp<dut.rp || dut.wp-dut.rp>16)) $fatal(1,"FIFO occupancy");
        if(dut.issue) begin
            if(issued_total-written_total>=16) $fatal(1,"reference queue overflow");
            if(enc) begin
                if(dut.sample!==stream[issued_total>>1][32*(issued_total%2)+:32])
                    $fatal(1,"sample word order");
                if(dut.draw_idx!==(issued_total%weight)) $fatal(1,"sample index");
                exact_product={16'b0,dut.sample}*(dut.n-dut.draw_idx);
                reference_queue[issued_total%16]=exact_product[47:32]+dut.draw_idx;
            end else reference_queue[issued_total%16]=dut.reservoir[23:0]%dut.n;
            issued_total=issued_total+1;
        end
        if(dut.write_pending) begin
            if(written_total>=issued_total || dut.mapped!==reference_queue[written_total%16])
                $fatal(1,"sample mapping mismatch");
            written_total=written_total+1;
        end
        if(done && (issued_total!=written_total || written_total!=total+retries ||
                    pruned!=(enc ? 2*weight : 0))) $fatal(1,"incomplete stream");
    end
end
