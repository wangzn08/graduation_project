// 第三十六轮。原实例继续从 early、half_ready 连续读取；同输入副本自 quarter_ready 重新读 r2。
reg [7:0] q_addr=0;
wire [15:0] q_position;
wire q_take, q_done, q_early, q_y, q_half, q_quarter;
hqc_tri_support q_reader(.pos_addr(q_addr),.position(q_position),.take(q_take),.done(q_done),
                        .vector(),.early(q_early),.y_ready(q_y),.half_ready(q_half),
                        .quarter_ready(q_quarter),.*);

integer q_file, q_edge, q_at, q_begin, q_mid, q_count, q_captured, q_next, q_age, q_reads;
integer q_first_read, q_last_read;
reg q_finished;
initial begin
    q_file=$fopen("QUARTER_FILE","w");
    if(!q_file) $fatal(1,"open quarter file");
end
always @(posedge clk) begin
    if(!rst_n || start) begin
        q_edge=0; q_at=-1; q_begin=-1; q_mid=-1; q_count=0; q_captured=0; q_next=-1;
        q_addr<=0; q_reads=0; q_first_read=-1; q_last_read=-1; q_finished=0;
    end else begin
        if({q_take,q_done,q_early,q_y,q_half,q_quarter}!==
           {take,done,early,y_ready,half_ready,quarter_ready}) $fatal(1,"reader timing");
        if(quarter_ready!==0 && quarter_ready!==1) $fatal(1,"unknown quarter pulse");
        if(trial>=0 && trial<trials && !q_finished) begin
            q_edge=q_edge+1;
            if(early) q_begin=q_edge;
            if(half_ready) q_mid=q_edge;
            if(enc && dut.group_id==2 && dut.save) q_count=q_count+1;
            if(quarter_ready) begin
                if(!enc || q_at!=-1 || q_begin<0 || q_mid>=0 || q_count!=(weight+3)/4 ||
                   dut.phase!==5 || dut.group_id!==2 || dut.count!==weight-1-q_count ||
                   dut.save || take || q_edge-q_begin!=1+2*q_count)
                    $fatal(1,"quarter launch trial=%0d",trial);
                q_at=q_edge;
                q_captured=q_count;
                q_next=dut.count;
            end
            if(q_at>=0) begin
                q_age=q_edge-q_at;
                if(!done && (take || dut.save!==q_age[0])) $fatal(1,"irregular r1 tail");
                if(q_age<weight) q_addr<=q_age;
                if(q_age>=2 && q_age<=weight+1) begin
                    if(q_position!==indices[q_age-2]) $fatal(1,"quarter r2 read trial=%0d age=%0d",trial,q_age);
                    if(q_age==2) q_first_read=q_edge;
                    q_last_read=q_edge;
                    q_reads=q_reads+1;
                end
            end
            if(done) begin
                if(enc ? (q_at<0 || q_reads!=weight || q_count!=weight ||
                          q_mid-q_at!=weight-2*q_captured || q_edge-q_at!=2*(weight-q_captured)+1) :
                         (q_at>=0 || q_reads!=0)) $fatal(1,"quarter coverage");
                $fdisplay(q_file,"%0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d",
                          trial,q_begin,q_at,q_captured,q_next,q_mid,q_edge,q_reads,
                          q_first_read,q_last_read,q_count);
                q_finished=1;
            end
        end else if(quarter_ready) $fatal(1,"quarter outside active request");
    end
end
