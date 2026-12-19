// 第三十四轮第四版：叠加到公用采样测试台。提前发射后逐拍读 r2，读口延迟一拍。
integer since_early, boundaries;
always @(posedge clk) begin
    if(!rst_n || start) begin
        since_early = -1;
        boundaries = 0;
    end else if(trial>=0 && trial<trials) begin
        if(dut.phase!=0 && (^dut.pending_addr===1'bx || dut.pending_addr>dut.last ||
           (dut.phase!=3 && !dut.has_next && dut.pending_addr!==0))) $fatal(1,"pending read");
        if(dut.phase==9) boundaries=boundaries+1;
        if(early) begin
            if(!enc || since_early!=-1 || sent!=words || saved!=2*weight || take ||
               dut.phase!=6 || dut.group_id!=2 || boundaries!=2)
                $fatal(1,"early timing or duplicate");
            since_early = 0;
            pos_addr <= 0;
        end else if(since_early>=0) begin
            since_early = since_early+1;
            if(take || (done!==(since_early==2*weight+2))) $fatal(1,"early duration");
            if(since_early<weight) pos_addr <= since_early;
            if(since_early>=2 && since_early<=weight+1 && position!==indices[since_early-2])
                $fatal(1,"early support read");
        end
        if(done) begin
            if(enc ? (boundaries!=3 || since_early!=2*weight+2) :
                     (boundaries<2 || boundaries>retries+2 || since_early!=-1))
                $fatal(1,"group boundaries");
            since_early = -1;
        end
    end
end
