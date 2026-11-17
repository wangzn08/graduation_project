// Two-level parallel prefix avoids fourteen startup cycles of the SDF control.
module hqc_rm_stream8_registered (
    input wire clk,rst_n,init,start,
    input wire [127:0] rm_word_in[0:2],
    output wire ready,
    output logic [7:0] symbol_out,
    output logic done
);
    logic running_q,frame_q;
    logic [3:0] phase_q;
    logic [1:0] frame_slot_q;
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
    logic signed [9:0] transformed[0:7];
    logic [5:0] valid_pipe;
    logic [3:0] phase_pipe[0:5];
    logic [16:0] winner_q[0:3],best_q;
    logic peak_valid_q;
    logic [3:0] peak_phase_q;
    wire [16:0] batch=pick(pick(winner_q[0],winner_q[1]),pick(winner_q[2],winner_q[3]));
    wire [16:0] next_best=peak_phase_q==0 ? batch:pick(best_q,batch);
    assign ready=!running_q || phase_q==0;
    function automatic [16:0] pick(input logic [16:0] a,b);
        pick=b[16:8]>a[16:8] ? b:a;
    endfunction
    // Compute the first two DIF levels from the captured full input. The
    // three non-leading branches are stored locally; no replicated read RAM.
    for(genvar lane=0;lane<8;lane++) begin : g_prefix
        wire [1:0] count[0:3];
        for(genvar quarter=0;quarter<4;quarter++) begin : g_count
            wire [2:0] bits_in={
                accept ? rm_word_in[2][quarter*32+lane]:source_q[2][quarter][lane],
                accept ? rm_word_in[1][quarter*32+lane]:source_q[1][quarter][lane],
                accept ? rm_word_in[0][quarter*32+lane]:source_q[0][quarter][lane]};
            assign count[quarter]={1'b0,bits_in[0]}+{1'b0,bits_in[1]}+{1'b0,bits_in[2]};
        end
        wire [2:0] p0={1'b0,count[0]}+{1'b0,count[2]};
        wire [2:0] p1={1'b0,count[1]}+{1'b0,count[3]};
        wire signed [2:0] p2={1'b0,count[0]}-{1'b0,count[2]};
        wire signed [2:0] p3={1'b0,count[1]}-{1'b0,count[3]};
        wire signed [3:0] value[0:3],cached[1:3];
        assign value[0]=4'(p0)+4'(p1)-4'd6;
        assign value[1]=4'(p0)-4'(p1);
        assign value[2]=4'(p2)+4'(p3);
        assign value[3]=4'(p2)-4'(p3);
        for(genvar branch=1;branch<4;branch++) begin : g_cache
            assign prefix_write[branch][4*lane +:4]=value[branch];
            assign cached[branch]=prefix_read_q[branch][4*lane +:4];
        end
        assign prefix_data[lane]=phase_q[3:2]==0 ? value[0]:cached[phase_q[3:2]];
    end
    for(genvar branch=1;branch<4;branch++) begin : g_prefix_memory
        (* ram_style="block" *) logic [31:0] memory[0:15];
        always_ff @(posedge clk) if(tick && phase_q[3:2]==0)
            memory[{frame_slot_q,phase_q[1:0]}]<=prefix_write[branch];
        always_ff @(posedge clk) prefix_read_q[branch]<=memory[
            {phase_q==15 ? frame_slot_q+2'd1:frame_slot_q,2'(phase_q+1'b1)}];
    end
    wire active_reset=rst_n && !init;
    hqc_rm_sdf8_registered #(.WIDTH(4),.LOG_DELAY(1)) u_stage2(.clk,.rst_n(active_reset),.enable(tick),.in_data(prefix_data),.out_data(s2),.out_enable(en2));
    hqc_rm_sdf8 #(.WIDTH(5),.LOG_DELAY(0)) u_stage3(.clk,.rst_n(active_reset),.enable(en2),.in_data(s2),.out_data(s3),.out_enable(en3));
    logic signed [7:0] local0[0:7];
    logic signed [8:0] local1[0:7];
    logic signed [9:0] local2[0:7];
    always_comb begin
        for(int i=0;i<4;i++) begin local0[i]=8'(s3[i])+8'(s3[i+4]); local0[i+4]=8'(s3[i])-8'(s3[i+4]); end
        for(int group_id=0;group_id<2;group_id++) for(int i=0;i<2;i++) begin
            local1[4*group_id+i]=9'(local0[4*group_id+i])+9'(local0[4*group_id+i+2]);
            local1[4*group_id+i+2]=9'(local0[4*group_id+i])-9'(local0[4*group_id+i+2]);
        end
        for(int i=0;i<4;i++) begin local2[2*i]=10'(local1[2*i])+10'(local1[2*i+1]); local2[2*i+1]=10'(local1[2*i])-10'(local1[2*i+1]); end
    end
    always_ff @(posedge clk) begin
        for(int i=0;i<8;i++) transformed[i]<=local2[i];
        phase_pipe[0]<=phase_q;
        for(int i=1;i<6;i++) phase_pipe[i]<=phase_pipe[i-1];
        for(int i=0;i<3;i++) for(int quarter=0;quarter<4;quarter++)
            if(tick && phase_q[3:2]==0) source_q[i][quarter]<=accept ? rm_word_in[i][32*quarter+8 +:24]:source_q[i][quarter]>>8;
        if(valid_pipe[5]) begin
            for(int i=0;i<4;i++) begin
                logic [16:0] a,b;
                a={9'(transformed[2*i]<0 ? -transformed[2*i]:transformed[2*i]),transformed[2*i]>0,phase_pipe[5],3'(2*i)};
                b={9'(transformed[2*i+1]<0 ? -transformed[2*i+1]:transformed[2*i+1]),transformed[2*i+1]>0,phase_pipe[5],3'(2*i+1)};
                winner_q[i]<=pick(a,b);
            end
        end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin running_q<=0; phase_q<=0; frame_slot_q<=0; frame_q<=0; valid_pipe<=0; peak_valid_q<=0; peak_phase_q<=0; best_q<=0; done<=0; symbol_out<=0; end
        else if(init) begin running_q<=0; phase_q<=0; frame_q<=0; valid_pipe<=0; peak_valid_q<=0; done<=0; best_q<=0; end
        else begin
            if(accept) running_q<=1;
            if(tick) begin phase_q<=phase_q+1'b1; if(phase_q==15) frame_slot_q<=frame_slot_q+1'b1; if(phase_q==0) frame_q<=accept; end
            valid_pipe<={valid_pipe[4:0],tick && real_beat};
            peak_valid_q<=valid_pipe[5]; peak_phase_q<=phase_pipe[5]; done<=0;
            if(peak_valid_q) begin
                best_q<=next_best;
                if(peak_phase_q==15) begin symbol_out<=next_best[7:0]; done<=1; end
            end
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n && !init && start) assert(ready) else $fatal(1,"RM stream frame alignment");
`endif
endmodule
