`timescale 1ns/1ps
module tb_hqc51_decaps;
    // Encodings of the corresponding sequencer enum in docs/source.json.
    localparam logic [6:0] SEQ_ST_Y_SAMPLE = 7'd2;
    localparam logic [6:0] SEQ_ST_Y_COPY = 7'd3;
    localparam logic [6:0] SEQ_ST_X_SAMPLE = 7'd4;
    localparam logic [6:0] SEQ_ST_X_STOP = 7'd5;
    localparam logic [6:0] SEQ_ST_PREP_CLEAR = 7'd7;
    localparam logic [6:0] SEQ_ST_SCAT_MEM_WAIT = 7'd11;
    localparam logic [6:0] SEQ_ST_MUL_RUN = 7'd13;
    localparam logic [6:0] SEQ_ST_XOR_ISSUE = 7'd14;
    localparam logic [6:0] SEQ_ST_DONE = 7'd17;
    localparam logic [6:0] SEQ_EC_R2_COPY = 7'd22;
    localparam logic [6:0] SEQ_EC_R1_CLEAR = 7'd29;
    localparam logic [6:0] SEQ_EC_R1_SAMPLE = 7'd30;
    localparam logic [6:0] SEQ_EC_MUL_RUN = 7'd36;
    localparam logic [6:0] SEQ_EC_U_XOR_READ = 7'd38;
    localparam logic [6:0] SEQ_EC_S_PREP = 7'd40;
    localparam logic [6:0] SEQ_EC_V_XOR_READ = 7'd46;
    localparam logic [6:0] SEQ_DC_HH_RUN = 7'd49;
    localparam logic [6:0] SEQ_DC_Y_PREP = 7'd50;
    localparam logic [6:0] SEQ_DC_MUL_RUN = 7'd55;
    localparam logic [6:0] SEQ_DC_CODEC_START = 7'd59;
    localparam logic [6:0] SEQ_DC_CODEC_FEED = 7'd60;
    localparam logic [6:0] SEQ_DC_HJ_RUN = 7'd61;
    localparam logic [6:0] SEQ_DC_G_START = 7'd62;
    localparam logic [6:0] SEQ_EC_RNG_PREFILL = 7'd63;
    localparam logic [6:0] SEQ_ST_V51_COPY_S = 7'd65;

    import hqc_kem_pkg::*;
    logic clk=0, rst_n=0, start=0, ct_valid=0, ct_last=0;
    always #(6.667/2) clk=~clk;
    logic [255:0] seed;
    logic [63:0] ct_data;
    wire [255:0] k_out, seed_ek, seed_dk;
    wire key_ready,ct_ready,busy,done,rd_valid;
    wire [63:0] rd_data;
`ifdef HQC51_OUTPUT_ISOLATION
    localparam logic [9:0] PROBE_ADDR=10'd0;
`else
    localparam logic [9:0] PROBE_ADDR='1;
`endif
    hqc_kem_top dut(
        .clk,.rst_n,.start,.mode(DECAPS),.seed,.seed_ek_in('0),.m_in('0),.salt_in('0),
        .seed_dk_in('0),.sigma_in('0),.key_data('0),.key_valid(1'b0),.key_ready,.key_last(1'b0),
        .ct_data,.ct_valid,.ct_ready,.ct_last,.seed_ek,.seed_dk,
        .rd_vec('0),.rd_addr(PROBE_ADDR),.rd_data,.rd_valid,.k_out,.busy,.done);
    `define SEQ dut.u_fast_core.u_seq
    logic [7:0] ct[4433], dk[32], expected[32], hh[32], dk_pke[32], pk[2241], residual[2208];
    string vectors,base,prefix;
    int count, frames, minimum[2]='{88400,88400}, maximum[2]='{0,0};
    bit noncanonical_u;
    bit profile=$test$plusargs("profile");
`ifdef HQC51_KEM_RELEASE
    bit late_commit=$test$plusargs("late_commit");
    bit decoder_stress=$test$plusargs("decoder_stress");
    bit check_stress_message;
    logic [7:0] stress_symbols[46], stress_message[16];
    int stress_decode_start, stress_seen, stress_correctable=0, stress_bad=0;
`else
    localparam bit decoder_stress=1'b0;
`endif
    bit shared_ct=$test$plusargs("shared_ct");
`ifdef HQC51_PARALLEL_H
    bit delay_y=$test$plusargs("delay_y");
    initial if (delay_y) begin
        wait(rst_n && `SEQ.state_q==SEQ_ST_Y_SAMPLE);
        @(negedge clk);
        force `SEQ.tb_stall_y=1'b1;
        repeat (400) @(negedge clk);
        release `SEQ.tb_stall_y;
        $display("HQC51 TEST injected 400 clocks of Y source backpressure");
    end
`endif
    logic [7:0] cross_pair[2];
    int cross_cycles[2];
`ifdef HQC51_OUTPUT_ISOLATION
    logic [55:0] access_trace[88400];
    int first_access_difference=-1;
    int mul_read_enable_diff=-1, mul_read_addr_diff=-1;
    logic [19:0] bitmap_trace[88400];
    int first_bitmap_read_difference=-1, first_bitmap_write_difference=-1;
    int bitmap_read_enable_diff=-1, bitmap_write_enable_diff=-1;
    int bitmap_read_addr_diff=-1, bitmap_write_addr_diff=-1;
`endif
    int phase_cycle=0, phase_start=0;
    int y_first_word=-1;
    int y_last_word=-1, x_first_word=-1;
`ifdef HQC51_PAIR_H
`ifdef HQC51_DIRECT_X
`ifdef HQC51_S1_COMMIT_OVERLAP
    localparam int X_PROBE_LIMIT=552, X_PROBE_Y_ATTEMPTS=67;
`elsif HQC51_S1_LOOKAHEAD
    localparam int X_PROBE_LIMIT=382, X_PROBE_Y_ATTEMPTS=67;
`else
    localparam int X_PROBE_LIMIT=341, X_PROBE_Y_ATTEMPTS=67;
`endif
    bit delay_x=$test$plusargs("delay_x");
    bit support_join_probe=$test$plusargs("support_join_probe");
    bit miss_support_x=$test$plusargs("miss_support_x");
    bit y_release_probe=$test$plusargs("y_release_probe");
    bit miss_support_y=$test$plusargs("miss_support_y");
    bit joint_release_probe=$test$plusargs("joint_release_probe");
    wire [31:0] join_y_edge=y_release_probe ? (miss_support_y ? 574 : 573) : 554;
    wire [31:0] join_shift=join_y_edge-554;
    wire [31:0] join_bitmap_edge=1800+join_shift;
    wire probe_x_with_y=!y_release_probe || joint_release_probe;
`ifdef HQC51_S1_COMMIT_OVERLAP
    wire [31:0] probe_x_slip = miss_support_x ? (joint_release_probe ? 1 : 2) : 0;
    wire probe_x_direct = probe_x_slip <= 1;
`else
    wire [31:0] probe_x_slip = {31'd0,miss_support_x};
    wire probe_x_direct = !miss_support_x;
`endif
`ifdef HQC51_S1_COMMIT_OVERLAP
    localparam int Y_PROBE_RAW_TO_DONE=163, Y_PROBE_FIFO_DELAY=1;
    localparam int X_PROBE_FIRST_TO_DONE=153;
`else
    localparam int Y_PROBE_RAW_TO_DONE=247, Y_PROBE_FIFO_DELAY=0;
    localparam int X_PROBE_FIRST_TO_DONE=253;
`endif
    int join_jobs=0;
    initial if (support_join_probe) begin
        wait(rst_n && `SEQ.state_q==SEQ_ST_Y_SAMPLE);
        @(negedge clk);
        force `SEQ.tb_stall_y=1'b1;
        while (phase_cycle+1-phase_start<int'(join_y_edge)-Y_PROBE_RAW_TO_DONE) @(negedge clk);
        release `SEQ.tb_stall_y;
        if (probe_x_with_y) begin
            wait (`SEQ.state_q==SEQ_ST_X_SAMPLE);
            @(negedge clk);
            force `SEQ.tb_stall_x=1'b1;
            while (phase_cycle+1-phase_start<int'(join_bitmap_edge)-X_PROBE_FIRST_TO_DONE+int'(probe_x_slip)) @(negedge clk);
            release `SEQ.tb_stall_x;
        end
    end
    initial if (delay_x) begin
        wait(rst_n && `SEQ.state_q==SEQ_ST_X_SAMPLE);
        @(negedge clk);
        force `SEQ.tb_stall_x=1'b1;
        repeat (1100) @(negedge clk);
        release `SEQ.tb_stall_x;
        $display("HQC51 TEST injected 1100 clocks of X source backpressure");
    end
`else
    localparam int X_PROBE_LIMIT=301, X_PROBE_Y_ATTEMPTS=70;
`endif
`ifdef HQC51_S1_QUERY_FOLD
    localparam int Y_PROBE_LIMIT=125, Y_PROBE_LATE_LAUNCH=560;
`elsif HQC51_S1_EARLY_FOLD
    localparam int Y_PROBE_LIMIT=96, Y_PROBE_LATE_LAUNCH=557;
`elsif HQC51_S1_DIRECT_WORD
    localparam int Y_PROBE_LIMIT=82, Y_PROBE_LATE_LAUNCH=562;
`else
    localparam int Y_PROBE_LIMIT=76, Y_PROBE_LATE_LAUNCH=558;
`endif
    int y_probe_attempts=0, y_probe_word=0, x_probe_attempts=0, x_probe_word=0;
`ifdef HQC51_S1_COMMIT_OVERLAP
    bit x_probe_row_zero_seen;
`endif
    bit x_probe_preview_seen;
    wire [63:0] y_probe_data=probe_word(y_probe_word,y_probe_attempts);
    wire [63:0] x_probe_data=probe_word(x_probe_word,x_probe_attempts);
    initial begin
        if ($value$plusargs("x_budget_probe=%d",x_probe_attempts)) begin
            if (Y_PROBE_LIMIT!=125 || !(x_probe_attempts inside {X_PROBE_LIMIT,X_PROBE_LIMIT+1}))
                $fatal(1,"Invalid X budget probe");
            y_probe_attempts=X_PROBE_Y_ATTEMPTS;
        end else if ($value$plusargs("y_budget_probe=%d",y_probe_attempts) &&
                     !(y_probe_attempts inside {Y_PROBE_LIMIT,Y_PROBE_LIMIT+1})
`ifdef HQC51_DIRECT_X
                     && !(y_probe_attempts inside {130,131})
`endif
`ifdef HQC51_S1_LOOKAHEAD
                     && !(y_probe_attempts inside {134,135,140,141})
`endif
`ifdef HQC51_S1_COMMIT_OVERLAP
                     && !(y_probe_attempts inside {202,203})
`endif
        )
            $fatal(1,"Invalid Y budget probe");
        if (y_probe_attempts!=0) begin
            wait (rst_n && `SEQ.state_q==SEQ_ST_Y_SAMPLE);
            force `SEQ.samp_rand_data=y_probe_data;
            wait (`SEQ.state_q==SEQ_ST_X_SAMPLE);
            release `SEQ.samp_rand_data;
            if (x_probe_attempts!=0) begin
                force `SEQ.samp_rand_data=x_probe_data;
                wait (`SEQ.state_q==SEQ_ST_X_STOP);
                release `SEQ.samp_rand_data;
            end
        end
    end
    function automatic logic [63:0] probe_word(input int word_index,attempts);
        for (int b=0;b<8;b++) begin
            int offset, position, residue;
            offset=8*word_index+b;
            position=offset/3;
            residue=position>attempts-67 ? position-(attempts-67) : 0;
            probe_word[8*b+:8]=8'(residue >> (8*(offset%3)));
        end
    endfunction
    always @(posedge clk) if (rst_n && y_probe_attempts!=0 && `SEQ.samp_rand_valid && `SEQ.samp_rand_ready) begin
        if (`SEQ.state_q==SEQ_ST_Y_SAMPLE) y_probe_word <= y_probe_word+1;
        if (`SEQ.state_q==SEQ_ST_X_SAMPLE) x_probe_word <= x_probe_word+1;
    end
    always @(negedge clk) if (rst_n && y_probe_attempts!=0 && x_probe_attempts==0 && `SEQ.state_q==SEQ_ST_X_SAMPLE) begin
        int expected_launch;
        expected_launch=y_probe_attempts==Y_PROBE_LIMIT ? 556 : Y_PROBE_LATE_LAUNCH;
`ifdef HQC51_DIRECT_X
        if (y_probe_attempts==130) expected_launch=572;
        if (y_probe_attempts==131) expected_launch=576;
`endif
`ifdef HQC51_S1_LOOKAHEAD
        case (y_probe_attempts)
            134: expected_launch=556;
            135: expected_launch=557;
            140: expected_launch=573;
            141: expected_launch=576;
            default: ;
        endcase
`endif
`ifdef HQC51_S1_COMMIT_OVERLAP
        if (y_probe_attempts==202) expected_launch=573;
        if (y_probe_attempts==203) expected_launch=576;
`endif
        if (`SEQ.y_rand_bytes_used_q!==16'(3*y_probe_attempts) ||
            phase_cycle+1-phase_start!=expected_launch)
            $fatal(1,"Y budget boundary differs: attempts=%0d bytes=%0d launch=%0d",
                   y_probe_attempts,`SEQ.y_rand_bytes_used_q,phase_cycle+1-phase_start);
        $display("HQC51 Y BUDGET PROBE PASS: attempts=%0d",y_probe_attempts);
        $finish;
    end
    always @(negedge clk) if (rst_n && x_probe_attempts!=0 && x_probe_preview_seen && `SEQ.state_q!=SEQ_ST_X_SAMPLE) begin
        if (`SEQ.x_rand_bytes_used_q!==16'(3*x_probe_attempts)) $fatal(1,"X budget probe consumed the wrong byte count");
`ifdef HQC51_S1_COMMIT_OVERLAP
        if (x_probe_attempts==X_PROBE_LIMIT && !x_probe_row_zero_seen)
            $fatal(1,"X budget probe did not observe the committed first bitmap row");
`endif
        $display("HQC51 X BUDGET PROBE PASS: attempts=%0d",x_probe_attempts);
        $finish;
    end
`endif
`ifdef HQC51_FO_RETIRE
    int fo_words[2];
`endif
    logic [6:0] prior_state;
    logic prior_hj_done, prior_h_ready;
    always @(posedge clk) begin
        phase_cycle++;
`ifdef HQC51_KEM_RELEASE
        if (decoder_stress && rst_n) begin
            if (`SEQ.codec_start_q && `SEQ.state_q==SEQ_DC_CODEC_START) begin
                stress_decode_start=phase_cycle;
                stress_seen=0;
            end
            if (`SEQ.state_q==SEQ_DC_CODEC_FEED && `SEQ.u_codec.u_impl.rm_done) begin
                if (stress_seen>=46 || `SEQ.u_codec.u_impl.rm_symbol !== stress_symbols[stress_seen])
                    $fatal(1,"Decaps stress RM symbol mismatch %s at %0d",prefix,stress_seen);
                stress_seen++;
            end
            if (`SEQ.state_q==SEQ_DC_CODEC_FEED && `SEQ.codec_out_valid && `SEQ.codec_out_ready) begin
                if (stress_seen!=46 || phase_cycle-stress_decode_start!=1273 ||
                    $isunknown(`SEQ.u_codec.uncorrectable))
                    $fatal(1,"Decaps decoder schedule or status mismatch %s duration=%0d symbols=%0d",
                           prefix,phase_cycle-stress_decode_start,stress_seen);
                if (`SEQ.u_codec.uncorrectable) stress_bad++;
                else stress_correctable++;
                if (check_stress_message) begin
                    if (`SEQ.u_codec.uncorrectable) $fatal(1,"RS15 stress residual was not corrected");
                    foreach (stress_message[b])
                        if (`SEQ.codec_out_word[8*b+:8] !== stress_message[b])
                            $fatal(1,"RS15 stress message mismatch at byte %0d",b);
                end
                $display("DEC_DECODER_STRESS %s decode_clocks=%0d uncorrectable=%0b",
                         prefix,phase_cycle-stress_decode_start,`SEQ.u_codec.uncorrectable);
            end
        end
`endif
        if (`SEQ.start_accept) begin
            phase_start=phase_cycle;
            y_first_word=-1;
            y_last_word=-1;
            x_first_word=-1;
`ifdef HQC51_DIRECT_X
            if (support_join_probe) join_jobs++;
`endif
        end
        if (profile && rst_n && `SEQ.state_q==SEQ_ST_Y_SAMPLE) begin
            if (`SEQ.samp_rand_valid && `SEQ.samp_rand_ready) begin
                y_last_word=phase_cycle-phase_start;
                if (y_first_word<0) y_first_word=y_last_word;
            end
            if (`SEQ.samp_done) begin
                $display("DECAPS Y SERVICE %s first_word=%0d sampler_done=%0d bytes=%0d last_word=%0d",
                         prefix,y_first_word,phase_cycle-phase_start,`SEQ.samp_rand_bytes_used,y_last_word);
`ifdef HQC51_DIRECT_X
                if (support_join_probe && join_jobs==1 &&
                    (y_first_word!=int'(join_y_edge)-Y_PROBE_RAW_TO_DONE+Y_PROBE_FIFO_DELAY ||
                     phase_cycle-phase_start!=int'(join_y_edge) ||
                     `SEQ.samp_rand_bytes_used!==16'd213))
                    $fatal(1,"Support join Y probe did not hit the requested sampler edge");
`endif
            end
        end
        if (profile && rst_n && `SEQ.state_q==SEQ_ST_X_SAMPLE) begin
            if (x_first_word<0 && `SEQ.samp_rand_valid && `SEQ.samp_rand_ready)
                x_first_word=phase_cycle-phase_start;
            if (`SEQ.samp_done) begin
                $display("DECAPS X SERVICE %s first_word=%0d sampler_done=%0d bytes=%0d y_bytes=%0d",
                         prefix,x_first_word,phase_cycle-phase_start,`SEQ.samp_rand_bytes_used,`SEQ.y_rand_bytes_used_q);
`ifdef HQC51_DIRECT_X
                if (support_join_probe && probe_x_with_y && join_jobs==1 &&
                    (x_first_word!=int'(join_bitmap_edge)-X_PROBE_FIRST_TO_DONE+int'(probe_x_slip) ||
                     phase_cycle-phase_start!=int'(join_bitmap_edge)+int'(probe_x_slip) || `SEQ.samp_rand_bytes_used!==16'd201))
                    $fatal(1,"Support join X probe did not hit the requested sampler edge");
`endif
            end
        end
`ifdef HQC51_DIRECT_X
        if (profile && rst_n && support_join_probe && probe_x_with_y && join_jobs==1 &&
            phase_cycle-phase_start==int'(join_bitmap_edge)) begin
            if (`SEQ.direct_r1_read !== probe_x_direct ||
                (probe_x_direct && `SEQ.direct_r1_addr !== 8'd0))
                $fatal(1,"Support join probe selected the wrong X bitmap read");
            $display("HQC51 SUPPORT JOIN PROBE y_done=%0d x_done=%0d bitmap_edge=%0d direct_x=%0b",
                     join_y_edge,join_bitmap_edge+int'(probe_x_slip),join_bitmap_edge,`SEQ.direct_r1_read);
        end
`endif
        if (profile && rst_n && `SEQ.kg_early_mul_q && `SEQ.mul_preview_valid && `SEQ.mul_preview_addr==0) begin
            $display("DECAPS X JOIN %s first_preview=%0d state=%0d",
                     prefix,phase_cycle-phase_start,`SEQ.state_q);
`ifdef HQC51_DIRECT_X
            if (support_join_probe && join_jobs==1) begin
                if (phase_cycle-phase_start!=1798+int'(join_shift))
                    $fatal(1,"Support join probe moved preview outside the expected calendar");
                if (y_release_probe && !joint_release_probe) begin
                    if (!`SEQ.kg_x_stream) $fatal(1,"Y release probe failed to keep direct X");
                    $display("HQC51 SUPPORT Y RELEASE PROBE y_done=%0d preview=%0d",
                             join_y_edge,phase_cycle-phase_start);
                end
            end
`endif
`ifdef HQC51_PAIR_H
            if (x_probe_attempts!=0) begin
                if (phase_cycle-phase_start!=1798 ||
`ifdef HQC51_S1_LOOKAHEAD
                    1'b0)
`elsif HQC51_DIRECT_X
                    (`SEQ.kg_x_stream !== (x_probe_attempts==X_PROBE_LIMIT)))
`else
                    ((`SEQ.state_q==SEQ_ST_MUL_RUN)!=(x_probe_attempts==X_PROBE_LIMIT)))
`endif
                    $fatal(1,"X budget boundary differs from the model");
`ifndef HQC51_S1_LOOKAHEAD
                x_probe_preview_seen=1;
`endif
            end
`endif
        end
`ifdef HQC51_S1_LOOKAHEAD
`ifdef HQC51_S1_COMMIT_OVERLAP
        if (profile && rst_n && x_probe_attempts==X_PROBE_LIMIT && phase_cycle-phase_start==1801) begin
            if (`SEQ.dense_support_valid !== 1'b1 ||
                `SEQ.dense_support_data !== {61'b0,{67{1'b1}}})
                $fatal(1,"Early X read omitted a committed bit in row zero");
            x_probe_row_zero_seen=1;
            $display("HQC51 X FIRST BITMAP ROW PASS: final committed bit=66");
        end
`endif
        if (profile && rst_n && x_probe_attempts!=0 && phase_cycle-phase_start==1800) begin
            if (`SEQ.direct_r1_read !== (x_probe_attempts==X_PROBE_LIMIT))
                $fatal(1,"Lookahead X did not match the physical bitmap read boundary");
            x_probe_preview_seen=1;
        end
`endif
        if (profile && rst_n && `SEQ.state_q != prior_state &&
            (`SEQ.state_q != SEQ_EC_V_XOR_READ || `SEQ.xor_addr_q == 0))
            case (`SEQ.state_q)
                SEQ_ST_Y_SAMPLE, SEQ_ST_Y_COPY, SEQ_ST_X_SAMPLE, SEQ_ST_X_STOP,
                SEQ_ST_PREP_CLEAR, SEQ_ST_SCAT_MEM_WAIT, SEQ_ST_MUL_RUN, SEQ_ST_XOR_ISSUE,
                SEQ_ST_V51_COPY_S, SEQ_DC_Y_PREP,
                SEQ_DC_HH_RUN, SEQ_DC_MUL_RUN, SEQ_DC_CODEC_START, SEQ_DC_HJ_RUN, SEQ_DC_G_START,
                SEQ_EC_RNG_PREFILL, SEQ_EC_R2_COPY, SEQ_EC_U_XOR_READ,
                SEQ_EC_MUL_RUN, SEQ_EC_S_PREP, SEQ_EC_V_XOR_READ, SEQ_ST_DONE:
                    $display("DECAPS PROFILE %s cycle=%0d state=%0d",prefix,phase_cycle-phase_start,`SEQ.state_q);
                default: ;
            endcase
        prior_state=`SEQ.state_q;
        if (profile && rst_n && `SEQ.dec_reenc_q && `SEQ.samp_done &&
            (`SEQ.state_q==SEQ_EC_R1_SAMPLE || `SEQ.state_q==SEQ_EC_R1_CLEAR))
            $display("DECAPS EVENT %s cycle=%0d residual_fo_r1_ready",prefix,phase_cycle-phase_start);
        if (profile && rst_n && `SEQ.state_q == SEQ_DC_CODEC_FEED) begin
            if (`SEQ.codec_out_valid && `SEQ.codec_out_ready)
                $display("DECAPS EVENT %s cycle=%0d codec_message",prefix,phase_cycle-phase_start);
            if (`SEQ.dc_hj_done_q && !prior_hj_done)
                $display("DECAPS EVENT %s cycle=%0d rejection_hash_done",prefix,phase_cycle-phase_start);
            if (`SEQ.dec_h_ready_q && !prior_h_ready)
                $display("DECAPS EVENT %s cycle=%0d reencrypt_h_ready",prefix,phase_cycle-phase_start);
        end
        if (profile && rst_n && `SEQ.state_q==SEQ_EC_RNG_PREFILL && `SEQ.mul_start_q)
            $display("DECAPS EVENT %s cycle=%0d r2_product_early_start",prefix,phase_cycle-phase_start);
        if (profile && rst_n && `SEQ.dec_reenc_q && !`SEQ.enc_mul_phase_q &&
            `SEQ.mul_preview_valid && `SEQ.mul_preview_addr==0)
            $display("DECAPS EVENT %s cycle=%0d reencrypt_u_first_preview state=%0d",
                     prefix,phase_cycle-phase_start,`SEQ.state_q);
        prior_hj_done=`SEQ.dc_hj_done_q;
        prior_h_ready=`SEQ.dec_h_ready_q;
        if (start) frames=0;
`ifdef HQC51_FO_RETIRE
        if (`SEQ.start_accept) begin
            fo_words[0]=0;
            fo_words[1]=0;
        end
        if (rst_n && `SEQ.fo_compare_fire) begin
            int part, word, base_byte, length;
            logic [127:0] original;
            part=int'(`SEQ.fo_v_retire);
            word=fo_words[part];
            base_byte=part ? 2209 : 0;
            length=part ? 2208 : 2209;
            original='0;
            for(int b=0;b<16;b++)
                if (16*word+b<length) original[8*b +:8]=ct[base_byte+16*word+b];
            if (!(`SEQ.fo_u_stream || `SEQ.fo_v_retire) ||
                word != int'(`SEQ.xor_addr_q) || `SEQ.mem_seq_rdata !== original)
                $fatal(1,"FO retirement original mismatch %s part=%0d word=%0d",prefix,part,word);
            fo_words[part]++;
        end
`endif
        if (rst_n && `SEQ.dec_codec_payload_valid && `SEQ.codec_in_ready &&
            `SEQ.state_q == SEQ_DC_CODEC_FEED) begin
            if (frames>=138) $fatal(1,"Extra residual beat");
            for(int b=0;b<16;b++)
                if (!noncanonical_u && `SEQ.dec_codec_payload[8*b +:8] !== residual[16*frames+b])
                    $fatal(1,"Residual mismatch %s word=%0d byte=%0d actual=%h expected=%h",
                           prefix,frames,b,`SEQ.dec_codec_payload[8*b +:8],residual[16*frames+b]);
            frames++;
        end
    end

    int first_case;
    initial begin
        if (!$value$plusargs("vectors=%s",vectors)) $fatal(1,"Missing vectors");
        if (!$value$plusargs("cases=%d",count)) count=100;
        if (!$value$plusargs("first_case=%d",first_case)) first_case=0;
        if (count<1 || first_case<0 || count+first_case>100) $fatal(1,"Invalid test range");
        if (first_case!=0 && (shared_ct || decoder_stress))
            $fatal(1,"first_case applies to normal KAT vectors");
        if (shared_ct) begin
            if (count!=2) $fatal(1,"Shared ciphertext test requires two secrets");
            foreach(cross_pair[j]) cross_pair[j]='x;
            $readmemh({vectors,"/cross_pair.mem"},cross_pair);
            if ($isunknown({cross_pair[0],cross_pair[1]}) ||
                cross_pair[0]>=100 || cross_pair[1]>=100 || cross_pair[0]==cross_pair[1])
                $fatal(1,"Invalid shared ciphertext pair");
        end
        wait (glbl.GSR === 1'b0);
        repeat(16) @(negedge clk);
        rst_n=1;
        wait(`SEQ.vectors_ready);
        @(negedge clk);
        for(int j=0;j<count;j++) for(int reject=int'(shared_ct || decoder_stress);reject<2;reject++) begin
            int cycles, i;
`ifdef HQC51_KEM_RELEASE
            int commit_edge;
`endif
            i=shared_ct ? int'(cross_pair[j]) : first_case+j;
            if (shared_ct && j!=0) begin
                rst_n=0;
                repeat (16) @(negedge clk);
                rst_n=1;
                wait(`SEQ.vectors_ready);
                @(negedge clk);
            end
            base=$sformatf("%s/case_%0d%0d%0d",vectors,i/100,i/10%10,i%10);
            prefix=decoder_stress ? {base,"_stress_"} : shared_ct ? {base,"_cross_"} : reject ? {base,"_reject_"} : {base,"_"};
`ifdef HQC51_KEM_RELEASE
            if (decoder_stress) begin
                foreach (stress_symbols[b]) stress_symbols[b]='x;
                $readmemh({prefix,"rm_symbols.mem"},stress_symbols);
                check_stress_message=i==3;
                if (check_stress_message) begin
                    foreach (stress_message[b]) stress_message[b]='x;
                    $readmemh({prefix,"message.mem"},stress_message);
                end
            end
`endif
            foreach(ct[j]) ct[j]='x;
            foreach(dk[j]) begin dk[j]='x; expected[j]='x; hh[j]='x; dk_pke[j]='x; end
            foreach(pk[j]) pk[j]='x;
            foreach(residual[j]) residual[j]='x;
            $readmemh(shared_ct ? {vectors,"/cross_ct.mem"} : {prefix,"ct.mem"},ct);
            $readmemh({prefix,"key.mem"},expected);
            $readmemh({prefix,"residual.mem"},residual);
            $readmemh({base,"_dk.mem"},dk);
            $readmemh({base,"_hash_ek.mem"},hh);
            $readmemh({base,"_ek.mem"},pk);
            $readmemh({base,"_seed_dk.mem"},dk_pke);
            foreach(dk[j]) begin
                if ($isunknown({dk[j],expected[j],dk_pke[j],hh[j],pk[j]})) $fatal(1,"Missing key fixture");
                seed[8*j +:8]=dk[j];
            end
            foreach(ct[j]) if ($isunknown(ct[j])) $fatal(1,"Missing ct fixture byte");
            noncanonical_u=|ct[2208][7:5];
            if (shared_ct && noncanonical_u) $fatal(1,"Shared ciphertext must use canonical U");
            if (noncanonical_u && !reject) $fatal(1,"Valid fixture has noncanonical U");
            foreach(residual[j]) if ($isunknown(residual[j])) $fatal(1,"Missing residual fixture byte");
            for(int w=0;w<555;w++) begin
                ct_data='0;
                for(int b=0;b<8;b++) if (8*w+b<4433) ct_data[8*b +:8]=ct[8*w+b];
                ct_last=w==554;
                ct_valid=1;
                do @(posedge clk); while (!ct_ready);
                @(negedge clk);
            end
            ct_valid=0; ct_last=0; start=1;
            @(negedge clk);
            start=0;
            if (!busy) $fatal(1,"Decaps rejected the loaded ciphertext");
            cycles=0;
`ifdef HQC51_KEM_RELEASE
            commit_edge=-1;
`endif
            while (!done && cycles<88400) begin
`ifdef HQC51_OUTPUT_ISOLATION
                logic [55:0] active_access;
                if ({busy,key_ready,ct_ready,rd_valid,rd_data,seed_ek,seed_dk,k_out} !==
                    {1'b1,3'b0,64'b0,768'b0})
                    $fatal(1,"Decaps port trace changed before release at cycle %0d",cycles);
                if (shared_ct) begin
                    logic sample_phase, bitmap_read, bitmap_write;
                    logic [19:0] bitmap_access;
                    sample_phase=`SEQ.state_q==SEQ_ST_Y_SAMPLE || `SEQ.state_q==SEQ_ST_X_SAMPLE;
                    bitmap_read=sample_phase && `SEQ.u_sampler.bitmap_query && `SEQ.u_sampler.bitmap_query_high;
                    bitmap_write=sample_phase && `SEQ.u_sampler.bitmap_high_write;
                    bitmap_access={bitmap_read, bitmap_read ? `SEQ.u_sampler.bitmap_query_target[14:6] : 9'd0,
                                   bitmap_write, bitmap_write ? `SEQ.u_sampler.bitmap_chosen[14:6] : 9'd0};
                    if ($isunknown(bitmap_access)) $fatal(1,"Unknown active Support1 bitmap access");
                    if (j==0) bitmap_trace[cycles]=bitmap_access;
                    else if (cycles<cross_cycles[0]) begin
                        if (first_bitmap_read_difference<0 && bitmap_trace[cycles][19:10] !== bitmap_access[19:10])
                            first_bitmap_read_difference=cycles;
                        if (first_bitmap_write_difference<0 && bitmap_trace[cycles][9:0] !== bitmap_access[9:0])
                            first_bitmap_write_difference=cycles;
                        if (bitmap_read_enable_diff<0 && bitmap_trace[cycles][19] != bitmap_read)
                            bitmap_read_enable_diff=cycles;
                        if (bitmap_write_enable_diff<0 && bitmap_trace[cycles][9] != bitmap_write)
                            bitmap_write_enable_diff=cycles;
                        if (bitmap_read_addr_diff<0 && bitmap_read && bitmap_trace[cycles][19] &&
                            bitmap_trace[cycles][18:10] != bitmap_access[18:10]) bitmap_read_addr_diff=cycles;
                        if (bitmap_write_addr_diff<0 && bitmap_write && bitmap_trace[cycles][9] &&
                            bitmap_trace[cycles][8:0] != bitmap_access[8:0]) bitmap_write_addr_diff=cycles;
                    end
                    active_access[55:48]=`SEQ.mem_mul_re;
                    for (int bank=0;bank<8;bank++)
                        active_access[6*bank+:6]=`SEQ.mem_mul_re[bank] ? `SEQ.mem_mul_row[bank] : 6'd0;
                    if ($isunknown(active_access)) $fatal(1,"Unknown active multiplier read trace");
                    if (j==0) access_trace[cycles]=active_access;
                    else if (cycles<cross_cycles[0]) begin
                        if (first_access_difference<0 && access_trace[cycles] !== active_access)
                            first_access_difference=cycles;
                        if (mul_read_enable_diff<0 && access_trace[cycles][55:48] != active_access[55:48])
                            mul_read_enable_diff=cycles;
                        for (int bank=0;bank<8;bank++) begin
                            if (mul_read_addr_diff<0 && access_trace[cycles][48+bank] && active_access[48+bank] &&
                                access_trace[cycles][6*bank+:6] != active_access[6*bank+:6])
                                mul_read_addr_diff=cycles;
                        end
                    end
                end
`endif
`ifdef HQC51_KEM_RELEASE
                if (`SEQ.state_q==SEQ_ST_DONE && !`SEQ.host_write_pending && commit_edge<0)
                    commit_edge=cycles;
                if (late_commit && cycles==44198) begin
                    $display("DEC_DEADLINE_TEST injected pending write before release");
                    force `SEQ.host_write_pending=1'b1;
                end
`endif
                @(negedge clk);
                cycles++;
            end
            if (!done) $fatal(1,"Decaps timeout %s state=%0d",prefix,`SEQ.state_q);
`ifdef HQC51_KEM_RELEASE
            if (commit_edge<0 && `SEQ.state_q==SEQ_ST_DONE && !`SEQ.host_write_pending) commit_edge=cycles;
            if (cycles!=44200 || commit_edge<0) $fatal(1,"Decaps deadline mismatch %s at %0d",prefix,cycles);
            $display("DEC_DEADLINE_TEST reject=%0d commit=%0d release=%0d",reject,commit_edge,cycles);
`endif
`ifdef HQC51_OUTPUT_ISOLATION
            if (busy !== 1'b0 || key_ready !== 1'b0 || ct_ready !== 1'b0)
                $fatal(1,"Decaps release handshake changed at cycle %0d",cycles);
`endif
            if (frames!=138) $fatal(1,"Missing residual beats %s got=%0d",prefix,frames);
`ifdef HQC51_FO_RETIRE
            if (fo_words[0]!=139 || fo_words[1]!=138)
                $fatal(1,"FO retirement coverage %s u=%0d v=%0d",prefix,fo_words[0],fo_words[1]);
`endif
            if (`SEQ.fo_mismatch_q !== (reject!=0)) $fatal(1,"Unexpected FO comparison result %s",prefix);
            foreach(dk[j]) begin
                if (seed_ek[8*j +:8] !== pk[j] || seed_dk[8*j +:8] !== dk_pke[j])
                    $fatal(1,"PKE seed mismatch case=%0d byte=%0d",i,j);
                if (`SEQ.hash_ek_q[8*j +:8] !== hh[j]) $fatal(1,"Rebuilt public key hash mismatch case=%0d byte=%0d",i,j);
                if (k_out[8*j +:8] !== expected[j])
                    $fatal(1,"Decaps key mismatch %s byte=%0d got=%h expected=%h FO mismatch=%b",
                           prefix,j,k_out[8*j +:8],expected[j],`SEQ.fo_mismatch_q);
            end
            if (cycles<minimum[reject]) minimum[reject]=cycles;
            if (cycles>maximum[reject]) maximum[reject]=cycles;
            if (shared_ct) begin
                cross_cycles[j]=cycles;
                $display("HQC51 SHARED_CT case=%0d cycles=%0d support1_y_bytes=%0d support1_x_bytes=%0d",
                         i, cycles, `SEQ.y_rand_bytes_used_q, `SEQ.x_rand_bytes_used_q);
            end
            @(negedge clk);
`ifdef HQC51_OUTPUT_ISOLATION
            if (done !== 1'b0) $fatal(1,"Decaps done did not deassert after one clock");
`endif
        end
`ifdef HQC51_OUTPUT_ISOLATION
        $display("HQC51 DECAPS_PORT_TRACE pre_release_quiet=1 single_cycle_done=1 first_mul_access_difference=%0d",
                 first_access_difference);
        if (shared_ct)
            $display("HQC51 SUPPORT1_BITMAP_TRACE first_read_difference=%0d first_write_difference=%0d",
                     first_bitmap_read_difference,first_bitmap_write_difference);
            $display("HQC51 SUPPORT1_BITMAP_DETAIL read_enable=%0d write_enable=%0d read_address=%0d write_address=%0d",
                     bitmap_read_enable_diff,bitmap_write_enable_diff,bitmap_read_addr_diff,bitmap_write_addr_diff);
            $display("HQC51 MUL_READ_DETAIL enable=%0d address=%0d",mul_read_enable_diff,mul_read_addr_diff);
`endif
`ifdef HQC51_KEM_RELEASE
        if (decoder_stress) begin
            if (stress_correctable+stress_bad!=count || stress_correctable==0 || stress_bad==0)
                $fatal(1,"Decaps decoder stress did not cover both decoder statuses");
            $display("HQC51 DECAPS DECODER STRESS PASS: cases=%0d correctable=%0d uncorrectable=%0d",
                     count,stress_correctable,stress_bad);
        end else
`endif
        if (shared_ct)
            $display("HQC51 SHARED_CT PASS: cases=2 deadline_equal=%0d", cross_cycles[0]==cross_cycles[1]);
        else $display("HQC51 DECAPS PASS: cases=%0d valid=%0d..%0d reject=%0d..%0d cycles",
                 count,minimum[0],maximum[0],minimum[1],maximum[1]);
        $finish;
    end
    initial begin #800000000; $fatal(1,"Testbench timeout"); end
    `undef SEQ
endmodule
