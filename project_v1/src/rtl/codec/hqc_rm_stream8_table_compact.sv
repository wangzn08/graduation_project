// Exact centered four-point ROM prefix, then a fixed eight-sample SDF pipe.
module hqc_rm_stream8_table
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    #(parameter bit SHARE_PREFIX_ROM=0)
`endif
(
    input wire clk,rst_n,init,start,
    input wire [127:0] rm_word_in[0:2],
    output wire ready,
    output logic [7:0] symbol_out,
    output logic done
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    ,output wire [31:0] shared_prefix_address,
    output wire shared_prefix_enable,shared_prefix_real,
    input wire [63:0] shared_prefix_coefficient
`endif
);
    logic running_q,frame_q;
    logic [3:0] phase_q;
    logic [1:0] frame_slot_q;
    logic [3:0] prefix_phase_q;
    logic tick_q;
    logic [23:0] source_q[0:2][0:3];
    wire accept=start && ready;
    wire tick=running_q || accept;
    wire real_beat=phase_q==0 ? accept:frame_q;
    wire signed [3:0] prefix_data[0:7];
    wire [31:0] prefix_write[1:3];
    logic [31:0] prefix_read_q[1:3];


    wire signed [4:0] s2[0:7];
    wire signed [5:0] s3[0:7];
    wire en2,en3;
`ifdef HQC_DECODE_RM_PAIR_PEAK
    logic [9:0] pair_peak_q[0:3];
`else
    logic signed [9:0] transformed[0:7];
`endif
    logic [6:0] valid_pipe;
    logic [3:0] phase_pipe[0:6];
    logic [16:0] best_q;
    logic peak_valid_q;
    logic [3:0] peak_phase_q;
`ifdef HQC_DECODE_RM_PEAK_RANK
    logic [16:0] half_q[0:1];
    for(genvar h=0;h<2;h++) begin : g_half_rank
        wire [16:0] left={1'b0,pair_peak_q[2*h][9:1],phase_pipe[6],2'(2*h),pair_peak_q[2*h][0]};
        wire [16:0] right={1'b0,pair_peak_q[2*h+1][9:1],phase_pipe[6],2'(2*h+1),pair_peak_q[2*h+1][0]};
        always_ff @(posedge clk) if(valid_pipe[6]) half_q[h]<=pick(left,right);
    end
    // Compare the two half winners and incumbent in parallel. Earlier
    // candidates win ties: incumbent, low half, then high half.
    wire first=peak_phase_q==0;
    wire low_gt=half_q[0][16:8]>best_q[16:8];
    wire high_gt=half_q[1][16:8]>best_q[16:8];
    wire high_over_low=half_q[1][16:8]>half_q[0][16:8];
    wire keep_best=!first && !low_gt && !high_gt;
    wire take_low=!high_over_low && (first || low_gt);
    wire take_high=high_over_low && (first || high_gt);
    wire [16:0] next_best=({17{keep_best}} & best_q) |
        ({17{take_low}} & half_q[0]) | ({17{take_high}} & half_q[1]);
    wire reduce_valid=peak_valid_q;
    wire [3:0] reduce_phase=peak_phase_q;
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n && !init && reduce_valid)
        assert($onehot({keep_best,take_low,take_high}) &&
               next_best === (first ? pick(half_q[0],half_q[1]):
                                     pick(best_q,pick(half_q[0],half_q[1]))))
            else $fatal(1,"RM parallel rank disagrees with ordered reduction");
`endif
`else
    logic [16:0] winner_q[0:3];
    wire [16:0] batch=pick(pick(winner_q[0],winner_q[1]),pick(winner_q[2],winner_q[3]));
`ifdef HQC_DECODE_RM_PEAK_PIPE
    logic [16:0] batch_q;
    logic batch_valid_q;
    always_ff @(posedge clk) if (peak_valid_q) batch_q<=batch;
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) batch_valid_q<=0;
        else batch_valid_q<=!init && peak_valid_q;
    // The batch carries its own phase; the strict comparison keeps the first tie.
    wire [16:0] reduce_item=batch_q;
    wire reduce_valid=batch_valid_q;
    wire [3:0] reduce_phase=batch_q[6:3];
`else
    wire [16:0] reduce_item=batch;
    wire reduce_valid=peak_valid_q;
    wire [3:0] reduce_phase=peak_phase_q;
`endif
    wire [16:0] next_best=reduce_phase==0 ? reduce_item:pick(best_q,reduce_item);
`endif
    assign ready=!running_q || phase_q==0;
    function automatic [16:0] pick(input logic [16:0] a,b);
        pick=b[16:8]>a[16:8] ? b:a;
    endfunction
    // Compute the first two DIF levels from the captured full input. The
    // three non-leading branches are stored locally; no replicated read RAM.
    wire [7:0] prefix_counts[0:7];
    wire [15:0] prefix_coefficients[0:7];
    wire prefix_enable=tick && phase_q[3:2]==0;
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    assign shared_prefix_enable=prefix_enable;
    assign shared_prefix_real=prefix_enable && real_beat;
    if(SHARE_PREFIX_ROM) begin : g_shared_prefix
        wire [7:0] local_counts[0:3];
        wire [15:0] local_coefficients[0:3];
        for(genvar lane=0;lane<4;lane++) begin : g_lane
            assign shared_prefix_address[8*lane +:8]=prefix_counts[lane];
            assign prefix_coefficients[lane]=shared_prefix_coefficient[16*lane +:16];
            assign local_counts[lane]=prefix_counts[4+lane];
            assign prefix_coefficients[4+lane]=local_coefficients[lane];
        end
        hqc_rm_prefix_rom8 #(.LANES(4)) u_local(.clk,.enable(prefix_enable),
            .counts(local_counts),.coefficients(local_coefficients));
    end else begin : g_local_prefix
        assign shared_prefix_address=0;
`endif
    hqc_rm_prefix_rom8 u_prefix_rom(.clk,.enable(prefix_enable),
        .counts(prefix_counts),.coefficients(prefix_coefficients));
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    end
`endif
    for(genvar lane=0;lane<8;lane++) begin : g_prefix
        wire signed [3:0] value[0:3],cached[1:3];
        for(genvar quarter=0;quarter<4;quarter++) begin : g_count
`ifdef HQC_DECODE_RM_STATIONARY_SOURCE
            wire [2:0] bits_in;
            for(genvar r=0;r<3;r++) begin : g_resident
                wire [31:0] source_bytes={source_q[r][quarter],rm_word_in[r][32*quarter +:8]};
                assign bits_in[r]=source_bytes[{phase_q[1:0],3'(lane)}];
            end
            assign prefix_counts[lane][2*quarter +:2]=real_beat ?
                ({1'b0,bits_in[0]}+{1'b0,bits_in[1]}+{1'b0,bits_in[2]}):2'd0;
`else
            wire [2:0] bits_in={
                accept ? rm_word_in[2][quarter*32+lane]:source_q[2][quarter][lane],
                accept ? rm_word_in[1][quarter*32+lane]:source_q[1][quarter][lane],
                accept ? rm_word_in[0][quarter*32+lane]:source_q[0][quarter][lane]};
            assign prefix_counts[lane][2*quarter +:2]=
                {1'b0,bits_in[0]}+{1'b0,bits_in[1]}+{1'b0,bits_in[2]};
`endif
            assign value[quarter]=prefix_coefficients[lane][4*quarter +:4];
        end
        for(genvar branch=1;branch<4;branch++) begin : g_cache
            assign prefix_write[branch][4*lane +:4]=value[branch];
            assign cached[branch]=prefix_read_q[branch][4*lane +:4];
        end
        assign prefix_data[lane]=prefix_phase_q[3:2]==0 ? value[0]:cached[prefix_phase_q[3:2]];
    end
    for(genvar branch=1;branch<4;branch++) begin : g_prefix_memory
        (* ram_style="distributed" *) logic [31:0] memory[0:15];
        always_ff @(posedge clk) if(tick_q && prefix_phase_q[3:2]==0)
            memory[{frame_slot_q,prefix_phase_q[1:0]}]<=prefix_write[branch];
        always_ff @(posedge clk) prefix_read_q[branch]<=memory[
            {prefix_phase_q==15 ? frame_slot_q+2'd1:frame_slot_q,2'(prefix_phase_q+1'b1)}];
    end
    wire active_reset=rst_n && !init;
    hqc_rm_sdf8_registered #(.WIDTH(4),.LOG_DELAY(1)) u_stage2(.clk,.rst_n(active_reset),.enable(tick_q),.in_data(prefix_data),.out_data(s2),.out_enable(en2));
    hqc_rm_sdf8_small #(.WIDTH(5),.LOG_DELAY(0)) u_stage3(.clk,.rst_n(active_reset),.enable(en2),.in_data(s2),.out_data(s3),.out_enable(en3));
    localparam int LOCAL0_W =
`ifdef HQC_DECODE_RM_PAIR_PEAK
        7;
`else
        8;
`endif
    localparam int LOCAL1_W=LOCAL0_W+1;
    logic signed [LOCAL0_W-1:0] local0[0:7];
    logic signed [LOCAL1_W-1:0] local1[0:7];
`ifndef HQC_DECODE_RM_PAIR_PEAK
    logic signed [9:0] local2[0:7];
`endif
    always_comb begin
        for(int i=0;i<4;i++) begin local0[i]=LOCAL0_W'(s3[i])+LOCAL0_W'(s3[i+4]); local0[i+4]=LOCAL0_W'(s3[i])-LOCAL0_W'(s3[i+4]); end
        for(int group_id=0;group_id<2;group_id++) for(int i=0;i<2;i++) begin
            local1[4*group_id+i]=LOCAL1_W'(local0[4*group_id+i])+LOCAL1_W'(local0[4*group_id+i+2]);
            local1[4*group_id+i+2]=LOCAL1_W'(local0[4*group_id+i])-LOCAL1_W'(local0[4*group_id+i+2]);
        end
`ifndef HQC_DECODE_RM_PAIR_PEAK
        for(int i=0;i<4;i++) begin local2[2*i]=10'(local1[2*i])+10'(local1[2*i+1]); local2[2*i+1]=10'(local1[2*i])-10'(local1[2*i+1]); end
`endif
    end
`ifdef HQC_DECODE_RM_PAIR_PEAK
    for(genvar i=0;i<4;i++) begin : g_pair_peak
        wire [9:0] peak;
        hqc_rm_pair_peak u_peak(.a(local1[2*i]),.b(local1[2*i+1]),.peak);
        always_ff @(posedge clk) pair_peak_q[i]<=peak;
`ifndef SYNTHESIS
        always @(posedge clk) if(rst_n && !init && valid_pipe[5]) begin
            int x,y;
            x=int'(local1[2*i]); y=int'(local1[2*i+1]);
            assert(x>=-96 && x<=96 && y>=-96 && y<=96)
                else $fatal(1,"RM pair exceeded exact arithmetic range");
        end
`endif
    end
`endif
    always_ff @(posedge clk) begin
`ifndef HQC_DECODE_RM_PAIR_PEAK
        for(int i=0;i<8;i++) transformed[i]<=local2[i];
`endif
        phase_pipe[0]<=phase_q;
        prefix_phase_q<=phase_q;
        for(int i=1;i<7;i++) phase_pipe[i]<=phase_pipe[i-1];
        for(int i=0;i<3;i++) for(int quarter=0;quarter<4;quarter++)
`ifdef HQC_DECODE_RM_STATIONARY_SOURCE
            if(accept) source_q[i][quarter]<=rm_word_in[i][32*quarter+8 +:24];
`else
            if(tick && phase_q[3:2]==0) source_q[i][quarter]<=accept ? rm_word_in[i][32*quarter+8 +:24]:source_q[i][quarter]>>8;
`endif
`ifndef HQC_DECODE_RM_PEAK_RANK
        if(valid_pipe[6]) begin
            for(int i=0;i<4;i++) begin
`ifdef HQC_DECODE_RM_PAIR_PEAK
                winner_q[i]<={1'b0,pair_peak_q[i][9:1],phase_pipe[6],2'(i),pair_peak_q[i][0]};
`else
                logic [16:0] a,b;
                a={9'(transformed[2*i]<0 ? -transformed[2*i]:transformed[2*i]),transformed[2*i]>0,phase_pipe[6],3'(2*i)};
                b={9'(transformed[2*i+1]<0 ? -transformed[2*i+1]:transformed[2*i+1]),transformed[2*i+1]>0,phase_pipe[6],3'(2*i+1)};
                winner_q[i]<=pick(a,b);
`endif
            end
        end
`endif
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin running_q<=0; tick_q<=0; phase_q<=0; frame_slot_q<=0; frame_q<=0; valid_pipe<=0; peak_valid_q<=0; peak_phase_q<=0; best_q<=0; done<=0; symbol_out<=0; end
        else if(init) begin running_q<=0; tick_q<=0; phase_q<=0; frame_slot_q<=0; frame_q<=0; valid_pipe<=0; peak_valid_q<=0; done<=0; best_q<=0; end
        else begin
            if(accept) running_q<=1;
            tick_q<=tick;
            if(tick_q && prefix_phase_q==15) frame_slot_q<=frame_slot_q+1'b1;
            if(tick) begin phase_q<=phase_q+1'b1; if(phase_q==0) frame_q<=accept; end
            valid_pipe<={valid_pipe[5:0],tick && real_beat};
            peak_valid_q<=valid_pipe[6]; peak_phase_q<=phase_pipe[6]; done<=0;
            if(reduce_valid) begin
                best_q<=next_best;
                if(reduce_phase==15) begin symbol_out<=next_best[7:0]; done<=1; end
            end
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n && !init && start) assert(ready) else $fatal(1,"RM stream frame alignment");
`endif
endmodule

`ifdef HQC_DECODE_RM_PAIR_PEAK
module hqc_rm_pair_peak (
    input wire signed [7:0] a,b,
    output wire [9:0] peak
);
    wire [7:0] ma=a[7] ? -a:a, mb=b[7] ? -b:b;
    // Opposite nonzero signs favor the difference; a zero gives a sum tie.
    wire difference=(a[7]^b[7]) && a!=0 && b!=0;
    wire positive=difference ? a>0 : !(a[7] || b[7]) && (a!=0 || b!=0);
    wire [7:0] magnitude=ma+mb;
    assign peak={magnitude,positive,difference};
endmodule
`endif
