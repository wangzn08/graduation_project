// 第三十五轮 LUT 版：同一组输入驱动原版 burst 与替换后的采样器，逐拍核对。
wire old_take, old_done, old_early;
wire [15:0] old_position;
wire [127:0] old_vector;
hqc_tri_support_golden reference(.take(old_take),.done(old_done),.early(old_early),
                                 .position(old_position),.vector(old_vector),.*);
always @(posedge clk) if(rst_n) begin
    if({take,done,early,position,vector}!=={old_take,old_done,old_early,old_position,old_vector})
        $fatal(1,"burst sampler port mismatch at trial %0d", trial);
    if({dut.b0,dut.c0,dut.phase,dut.issue,dut.write_pending,dut.save,dut.hit,dut.fill,
        dut.reservoir,dut.count,dut.group_id,dut.forwarded} !==
       {reference.b0,reference.c0,reference.phase,reference.issue,reference.write_pending,
        reference.save,reference.hit,reference.fill,reference.reservoir,reference.count,
        reference.group_id,reference.forwarded}) $fatal(1,"burst sampler state mismatch");
    if(dut.write_pending && dut.mapped!==reference.mapped) $fatal(1,"burst candidate mismatch");
end
