// Eight-sample/clock exact RM pipeline. Four SDF stages have fixed delays
// 8/4/2/1 beats; the last three stages operate within each eight-point beat.
module hqc_rm_sdf8 #(parameter int WIDTH=3, LOG_DELAY=3)(
    input wire clk,rst_n,enable,
    input wire signed [WIDTH-1:0] in_data[0:7],
    output logic signed [WIDTH:0] out_data[0:7],
    output logic out_enable
);
    localparam int DEPTH=1<<LOG_DELAY;
    logic [LOG_DELAY:0] phase_q;
    logic warm_q;
    wire upper=phase_q[LOG_DELAY];
    wire [LOG_DELAY:0] address=phase_q & (DEPTH-1);
    for(genvar lane=0;lane<8;lane++) begin : g_lane
        (* ram_style="distributed" *) logic signed [WIDTH:0] delay_line[0:DEPTH-1];
        wire signed [WIDTH:0] old=delay_line[address];
        wire signed [WIDTH:0] incoming=in_data[lane];
        always_ff @(posedge clk) if(enable) begin
            delay_line[address]<=upper ? old-incoming:incoming;
            out_data[lane]<=upper ? old+incoming:old;
        end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin phase_q<=0; warm_q<=0; out_enable<=0; end
        else begin
            out_enable<=0;
            if(enable) begin
                phase_q<=phase_q+1'b1;
                if(upper) warm_q<=1;
                out_enable<=warm_q || upper;
            end
        end
    end
endmodule

module hqc_rm_stream8 (
    input wire clk,rst_n,start,
    input wire [127:0] rm_word_in[0:2],
    output wire ready,
    output logic [7:0] symbol_out,
    output logic done
);
    logic running_q,frame_q;
    logic [3:0] phase_q;
    logic [127:0] source_q[0:2];
    wire accept=start && ready;
    wire tick=running_q || accept;
    wire real_beat=phase_q==0 ? accept:frame_q;
    wire signed [2:0] input_data[0:7];
    wire signed [3:0] s0[0:7];
    wire signed [4:0] s1[0:7];
    wire signed [5:0] s2[0:7];
    wire signed [6:0] s3[0:7];
    wire en0,en1,en2,en3;
    logic signed [9:0] transformed[0:7];
    logic [19:0] valid_pipe;
    logic [3:0] phase_pipe[0:19];
    logic [16:0] winner_q[0:3],best_q;
    logic peak_valid_q;
    logic [3:0] peak_phase_q;
    wire [16:0] batch=pick(pick(winner_q[0],winner_q[1]),pick(winner_q[2],winner_q[3]));
    wire [16:0] next_best=peak_phase_q==0 ? batch:pick(best_q,batch);
    assign ready=!running_q || phase_q==0;
    function automatic [16:0] pick(input logic [16:0] a,b);
        pick=b[16:8]>a[16:8] ? b:a;
    endfunction
    for(genvar lane=0;lane<8;lane++) begin : g_input
        wire [2:0] bits_in={accept ? rm_word_in[2][lane]:source_q[2][lane],
            accept ? rm_word_in[1][lane]:source_q[1][lane],
            accept ? rm_word_in[0][lane]:source_q[0][lane]};
        wire [1:0] count={1'b0,bits_in[0]}+{1'b0,bits_in[1]}+{1'b0,bits_in[2]};
        assign input_data[lane]=real_beat ? {count,1'b0}-3'd3:3'd0;
    end
    hqc_rm_sdf8 #(.WIDTH(3),.LOG_DELAY(3)) u_stage0(.clk,.rst_n,.enable(tick),.in_data(input_data),.out_data(s0),.out_enable(en0));
    hqc_rm_sdf8 #(.WIDTH(4),.LOG_DELAY(2)) u_stage1(.clk,.rst_n,.enable(en0),.in_data(s0),.out_data(s1),.out_enable(en1));
    hqc_rm_sdf8 #(.WIDTH(5),.LOG_DELAY(1)) u_stage2(.clk,.rst_n,.enable(en1),.in_data(s1),.out_data(s2),.out_enable(en2));
    hqc_rm_sdf8 #(.WIDTH(6),.LOG_DELAY(0)) u_stage3(.clk,.rst_n,.enable(en2),.in_data(s2),.out_data(s3),.out_enable(en3));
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
        for(int i=1;i<20;i++) phase_pipe[i]<=phase_pipe[i-1];
        for(int i=0;i<3;i++) if(tick) source_q[i]<=accept ? rm_word_in[i]>>8:source_q[i]>>8;
        if(valid_pipe[19]) begin
            for(int i=0;i<4;i++) begin
                logic [16:0] a,b;
                a={9'(transformed[2*i]<0 ? -transformed[2*i]:transformed[2*i]),transformed[2*i]>0,phase_pipe[19],3'(2*i)};
                b={9'(transformed[2*i+1]<0 ? -transformed[2*i+1]:transformed[2*i+1]),transformed[2*i+1]>0,phase_pipe[19],3'(2*i+1)};
                winner_q[i]<=pick(a,b);
            end
        end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin running_q<=0; phase_q<=0; frame_q<=0; valid_pipe<=0; peak_valid_q<=0; peak_phase_q<=0; best_q<=0; done<=0; symbol_out<=0; end
        else begin
            if(accept) running_q<=1;
            if(tick) begin phase_q<=phase_q+1'b1; if(phase_q==0) frame_q<=accept; end
            valid_pipe<={valid_pipe[18:0],tick && real_beat};
            peak_valid_q<=valid_pipe[19]; peak_phase_q<=phase_pipe[19]; done<=0;
            if(peak_valid_q) begin
                best_q<=next_best;
                if(peak_phase_q==15) begin symbol_out<=next_best[7:0]; done<=1; end
            end
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n && start) assert(ready) else $fatal(1,"RM stream frame alignment");
`endif
endmodule
