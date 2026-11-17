// Experimental RM decoder: arithmetic modulo 512 preserves every final
// centered correlation in [-192,192]. No wide DC lane or output load mux.
module hqc_rm_paircarry #(
    parameter int PEAK_LANES=32,
    parameter bit FOLD_FHT=0, STREAM_PEAK=1,
    parameter int TERMINAL_BITS=0, TERMINAL_W=10
) (
    input logic clk,rst_n,start,decode,
    input logic [7:0] symbol_in,
    input logic [127:0] rm_word_in[0:2],
    output wire [127:0] rm_word_out[0:2],
    output logic [7:0] symbol_out,
    output wire busy,done
);
    typedef enum logic [2:0] {IDLE,FHT,PEAK,DRAIN1,DRAIN2,FINISH} state_t;
    state_t state;
    logic [2:0] pass_q;
    logic [1:0] group_q;
    logic [8:0] metric[0:127];
    wire load=state==IDLE && start;
    logic [15:0] candidate[0:31],level1[0:15],level2[0:7];
    logic [15:0] level3[0:3],level4[0:1];
    logic [15:0] tree1_q[0:7],tree2_q[0:1];
    logic [15:0] best_q;
    logic [1:0] valid_q;
    wire [15:0] batch_best=winner(tree2_q[0],tree2_q[1]);
    wire [15:0] next_best=winner(best_q,batch_best);
    function automatic [15:0] winner(input logic [15:0] a,b);
        winner=b[15:8]>a[15:8] ? b:a;
    endfunction
    for(genvar i=0;i<64;i++) begin : g_butterfly
        wire [1:0] input_a={1'b0,rm_word_in[0][2*i]}+
            {1'b0,rm_word_in[1][2*i]}+{1'b0,rm_word_in[2][2*i]};
        wire [1:0] input_b={1'b0,rm_word_in[0][2*i+1]}+
            {1'b0,rm_word_in[1][2*i+1]}+{1'b0,rm_word_in[2][2*i+1]};
        wire [8:0] sum,difference;
        hqc_addsub9 u_pair(.a(metric[2*i]),.b(metric[2*i+1]),.sum,.difference);
        wire [2:0] initial_sum={1'b0,input_a}+{1'b0,input_b};
        wire [2:0] initial_diff={1'b0,input_a}-{1'b0,input_b}+3'd4;
        always_ff @(posedge clk) if(load || state==FHT) begin
            metric[i][2:0]<=load ? initial_sum:sum[2:0];
            metric[i+64][2:0]<=load ? initial_diff:difference[2:0];
        end
        // Unsigned three-bit biased load maps to native synchronous FF reset.
        always_ff @(posedge clk) begin
            if(load) begin metric[i][8:3]<=0; metric[i+64][8:3]<=0; end
            else if(state==FHT) begin metric[i][8:3]<=sum[8:3]; metric[i+64][8:3]<=difference[8:3]; end
        end
    end
    always_comb begin
        for(int i=0;i<32;i++) begin
            logic signed [8:0] centered;
            logic [7:0] magnitude;
            centered=metric[{group_q,5'(i)}] ^ ((group_q==0 && i==1) ? 9'd256:9'd0);
            centered=centered - ((group_q==0 && i==0) ? 9'd192:9'd0);
            magnitude=centered[8] ? 8'(-centered):8'(centered);
            candidate[i]={magnitude,centered>0,group_q,5'(i)};
        end
        for(int i=0;i<16;i++) level1[i]=winner(candidate[2*i],candidate[2*i+1]);
        for(int i=0;i<8;i++) level2[i]=winner(level1[2*i],level1[2*i+1]);
        for(int i=0;i<4;i++) level3[i]=winner(tree1_q[2*i],tree1_q[2*i+1]);
        for(int i=0;i<2;i++) level4[i]=winner(level3[2*i],level3[2*i+1]);
    end
    assign busy=state!=IDLE;
    assign done=state==FINISH;
    for(genvar i=0;i<3;i++) assign rm_word_out[i]=0;
    always_ff @(posedge clk) begin
        if(state==PEAK) for(int i=0;i<8;i++) tree1_q[i]<=level2[i];
        if(state==PEAK || state==DRAIN1) for(int i=0;i<2;i++) tree2_q[i]<=level4[i];
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin state<=IDLE; pass_q<=0; group_q<=0; valid_q<=0; best_q<=0; symbol_out<=0; end
        else begin
            valid_q<={valid_q[0],state==PEAK};
            if(valid_q[1]) best_q<=next_best;
            case(state)
                IDLE: if(start) begin state<=FHT; pass_q<=0; valid_q<=0; best_q<=0; end
                FHT: if(pass_q==5) begin state<=PEAK; group_q<=0; end else pass_q<=pass_q+1'b1;
                PEAK: if(group_q==3) state<=DRAIN1; else group_q<=group_q+1'b1;
                DRAIN1: state<=DRAIN2;
                DRAIN2: begin symbol_out<=next_best[7:0]; state<=FINISH; end
                FINISH: state<=IDLE;
                default: state<=IDLE;
            endcase
        end
    end
`ifndef SYNTHESIS
    initial assert(PEAK_LANES==32 && !FOLD_FHT && STREAM_PEAK && TERMINAL_BITS==0)
        else $fatal(1,"Unsupported modular RM configuration");
    always @(posedge clk) if(rst_n && load) assert(decode)
        else $fatal(1,"Modular RM experiment supports decoding only");
`endif
endmodule
