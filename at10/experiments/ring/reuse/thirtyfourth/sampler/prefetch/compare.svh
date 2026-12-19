// 第三十四轮第五版：同一驱动下并排运行第四版，逐沿比较端口和关键内部观测点。
wire old_take, old_done, old_early;
wire [15:0] old_position;
wire [127:0] old_vector;
hqc_tri_support_delta previous(.take(old_take), .done(old_done), .early(old_early),
                               .position(old_position), .vector(old_vector), .*);
always @(posedge clk) if(rst_n) begin
    if({take,done,early,position,vector}!=={old_take,old_done,old_early,old_position,old_vector})
        $fatal(1,"delta port mismatch, trial %0d",trial);
    if({dut.phase,dut.group_id,dut.count,dut.issue,dut.save,dut.hit,dut.candidate,dut.ahead,
        dut.fill,dut.reservoir,dut.clearing,dut.forwarded} !==
       {previous.phase,previous.group_id,previous.count,previous.issue,previous.save,previous.hit,
        previous.candidate,previous.ahead,previous.fill,previous.reservoir,previous.clearing,
        previous.forwarded}) $fatal(1,"delta internal mismatch, trial %0d",trial);
    if((dut.phase==3 || dut.phase==5) && dut.pending_addr!==previous.pending_addr)
        $fatal(1,"delta prefetch address mismatch");
    if((dut.phase==5 || dut.commit) && dut.has_next!==previous.has_next)
        $fatal(1,"delta next flag mismatch");
end
