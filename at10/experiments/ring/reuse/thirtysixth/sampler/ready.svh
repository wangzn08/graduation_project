// 第三十六轮。独立统计提交和提前启动。保持第 34 轮 early 读 r2 的前半段不变。
// 从 y_ready 或 half_ready 给出地址 0，每拍一项。同步读数据在随后的上升沿比较。
integer pulse_file, edge_no, y_at, half_at, early_at, last_y, y_writes, r1_writes;
integer y_retry, x_retry, reads, hits_read, step_no, slot_no, lane_i;
reg expect_y, finished;
initial begin
    pulse_file=$fopen("PULSE_FILE","w");
    if(!pulse_file) $fatal(1,"open pulse file");
end
always @(posedge clk) begin
    if(!rst_n || start) begin
        edge_no=0; y_at=-1; half_at=-1; early_at=-1; last_y=-1;
        y_writes=0; r1_writes=0; y_retry=0; x_retry=0; reads=0; hits_read=0;
        expect_y=0; finished=0;
    end else if(trial>=0 && trial<trials) begin
        if((y_ready!==0 && y_ready!==1) || (half_ready!==0 && half_ready!==1))
            $fatal(1,"unknown launch");
        if(finished && (y_ready || half_ready || early || done)) $fatal(1,"after done");
        if(!finished) begin
            edge_no=edge_no+1;
            if(y_ready!==expect_y) $fatal(1,"y launch must follow the final y write");
            expect_y=0;
            if(!enc && dut.phase==8 && dut.hit) begin
                if(dut.group_id==0) y_retry=y_retry+1;
                else x_retry=x_retry+1;
            end
            if(!enc && dut.save && dut.group_id==0) begin
                if(y_at>=0 || dut.count!==y_writes) $fatal(1,"late y write");
                y_writes=y_writes+1;
                last_y=edge_no;
                expect_y=y_writes==weight;
            end
            if(y_ready) begin
                if(enc || y_at>=0 || y_writes!=weight || last_y!=edge_no-1 ||
                   dut.group_id!==0 || dut.phase!==9 || dut.save || !dut.complete)
                    $fatal(1,"y launch");
                for(lane_i=0;lane_i<weight;lane_i=lane_i+1)
                    if(dut.support[lane_i]!==indices[lane_i]) $fatal(1,"uncommitted y");
                y_at=edge_no;
            end
            if(early) early_at=edge_no;
            if(enc && dut.save && dut.group_id==2) r1_writes=r1_writes+1;
            if(half_ready) begin
                if(!enc || half_at>=0 || early_at<0 || edge_no-early_at!=weight+1 ||
                   dut.phase!==5 || dut.group_id!==2 || dut.count!==weight/2-1 ||
                   r1_writes!=weight/2 || dut.save || take)
                    $fatal(1,"half launch");
                half_at=edge_no;
            end
            if(y_at>=0 || half_at>=0) begin
                step_no=edge_no-(enc ? half_at : y_at);
                if(enc && !done && (take || dut.save!==step_no[0]))
                    $fatal(1,"irregular last half");
                if(!enc && step_no>0 && dut.group_id!==1) $fatal(1,"expected x group");
                if(!done) pos_addr<=step_no%weight;
                if(step_no>=2) begin
                    slot_no=(step_no-2)%weight;
                    if(position!==indices[slot_no]) $fatal(1,"early read trial=%0d age=%0d",trial,step_no);
                    reads=reads+1;
                    if(!enc && dut.phase==8 && dut.hit) hits_read=hits_read+1;
                end
            end
            if(done) begin
                if(enc ? (y_at>=0 || half_at<0 || edge_no-half_at!=weight+1 ||
                          r1_writes!=weight || reads!=weight) :
                         (y_at<0 || half_at>=0 || early_at>=0 || reads<weight ||
                          y_retry+x_retry!=retries || hits_read!=x_retry))
                    $fatal(1,"launch coverage");
                $fdisplay(pulse_file,"%0d %0d %0d %0d %0d %0d %0d %0d %0d %0d",
                          trial,last_y,y_at,early_at,half_at,edge_no,reads,y_retry,x_retry,hits_read);
                finished=1;
            end
        end
    end
end
