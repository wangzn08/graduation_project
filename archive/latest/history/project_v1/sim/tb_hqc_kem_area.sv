`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// tb_hqc_kem : bit-exactness for the unified hqc_kem_top. Runs three sequential
// sub-tests on the SAME shared engine:
//   (1) KEYGEN  -> compares seed_ek, seed_dk, every word of s   (keygen golden)
//   (2) ENCAPS  -> compares every word of u, every word of v, K (encaps golden)
//   (3) DECAPS  -> compares K and optionally exercises the FO reject path
// -----------------------------------------------------------------------------
module tb_hqc_kem;
    import hqc_kem_pkg::*;
    localparam int N=17669, NWORDS=277, MAX_W=75, LOGN=15, W=64, OMEGA=66;
    localparam int N1=46, K=16, N2=384, MULT=3, OMEGA_R=75, OMEGA_E=75;
    localparam int N1N2W=(N1*N2)/64;
`ifdef PVAL
    localparam int P=`PVAL;
`else
    localparam int P=8;
`endif
`ifdef HQC_SDP_VECTORS
    logic clk=0; always #4 clk=~clk;
    task automatic wait_vectors_ready;
        repeat (10000) begin
            @(negedge clk);
            if (dut.u_fast_core.u_seq.vectors_ready === 1'b1) return;
        end
        $fatal(1, "SDP clock failed to lock");
    endtask
`else
    logic clk=0; always #5 clk=~clk;
    task automatic wait_vectors_ready;
    endtask
`endif
    logic rst_n, start, busy, done;
    mode_e mode;
    logic [255:0] seed, seed_ek, seed_dk, k_out;
    logic [255:0] seed_ek_in, seed_dk_in;
    logic [127:0] m_in, salt_in, sigma_in;
    // semantic input streams and streamed dense-vector output ports
    logic [63:0] key_data, ct_data;
    logic        key_valid, key_ready, key_last;
    logic        ct_valid, ct_ready, ct_last;
    logic [1:0]  rd_vec;
    logic [9:0]  rd_addr;
    logic [63:0] rd_data;
    logic        rd_valid;
    logic [63:0] rdw;            // scratch: one streamed output word

`ifdef HQC_HASH_MUL_OVERLAP
    always @(posedge clk) begin
        if (rst_n && dut.u_fast_core.u_seq.state_q == dut.u_fast_core.u_seq.DC_HJ_RUN &&
            dut.u_fast_core.u_seq.sp_sq_valid && dut.u_fast_core.u_seq.sp_sq_ready &&
            dut.u_fast_core.u_seq.hash_lane_q == 3) begin
            $display("SIM COVERAGE: HASH_MUL_JOIN %s",
                (dut.u_fast_core.u_seq.product_valid_q || dut.u_fast_core.u_seq.mul_done) ?
                "MUL_FIRST" : "HASH_FIRST");
        end
    end
`endif

`ifdef HQC_PROFILE
    // Count independent engines, not mutually exclusive sequencer buckets.
    // Sampling is pre-NBA; start_accept to done is the measured core interval.
    `define SEQ dut.u_fast_core.u_seq
    integer profile_fd, profile_job = 0, profile_mode;
    integer profile_cycles, profile_sp, profile_samp, profile_mul, profile_codec;
    integer profile_overlap, profile_idle, profile_msg, profile_random;
    integer profile_seq_rd, profile_seq_wr, profile_mul_rd, profile_result;
    integer profile_codec_aux;
    integer profile_sq_stall, profile_rand_stall;
    integer profile_states [0:63];
    integer profile_state_sq [0:63], profile_state_random [0:63];
    integer profile_state_mul [0:63];
    integer profile_dec_codec [0:15], profile_dec_rm [0:15], profile_dec_rs [0:63];
    integer profile_dec_rs_vector [0:7];
    integer profile_dec_input_stall;
    integer profile_mask;
    bit profile_active = 0;
    string profile_path;
`ifdef HQC_MUL_TRACE
    `define MUL `SEQ.u_mul
    integer multiplier_trace_fd;
    integer multiplier_ordinal = -1;
    integer multiplier_trace_cycle = 0;
    wire [7:0] multiplier_rmw;
    for (genvar bank=0; bank<8; bank++) begin : g_multiplier_trace
        assign multiplier_rmw[bank] = `MUL.contribution_valid[bank] &&
            `MUL.g_window.g_bank[bank].valid_q[`MUL.g_window.g_bank[bank].write_slot];
    end
    string multiplier_trace_path;
    initial begin
        if (!$value$plusargs("MULTIPLIER_TRACE_CSV=%s", multiplier_trace_path))
            $fatal(1, "HQC_MUL_TRACE requires MULTIPLIER_TRACE_CSV");
        multiplier_trace_fd = $fopen(multiplier_trace_path, "w");
        if (!multiplier_trace_fd) $fatal(1, "cannot open multiplier trace");
        $fwrite(multiplier_trace_fd, "%s", {"job,operation,cycle,state,group,read_mask,",
            "aligned,updates,rmw,unique_words,word_span,retire,output,early_tail,group_issue\n"});
    end
    always @(posedge clk) begin
        if (!rst_n || `SEQ.start_accept) begin
            multiplier_ordinal = -1;
            multiplier_trace_cycle = 0;
        end else begin
          multiplier_trace_cycle++;
          if (`MUL.busy || `MUL.start) begin
            int aligned,unique_words,low_word,high_word;
            if (`MUL.start && !`MUL.busy) multiplier_ordinal++;
            aligned=0; unique_words=0; low_word=139; high_word=0;
            for (int bank=0; bank<8; bank++) begin
                bit first_address;
                int word_index;
                aligned+=int'(`MUL.response_logical_valid[bank]);
                first_address=`MUL.contribution_valid[bank];
                word_index=int'(`MUL.contribution_addr[bank]);
                if (first_address) begin
                    if (word_index<low_word) low_word=word_index;
                    if (word_index>high_word) high_word=word_index;
                    for (int prev=0; prev<bank; prev++)
                        if (`MUL.contribution_valid[prev] &&
                            `MUL.contribution_addr[prev]==`MUL.contribution_addr[bank])
                            first_address=0;
                end
                unique_words+=int'(first_address);
            end
            $fwrite(multiplier_trace_fd, "%0d,%0d,%0d,%0d,%0d,%02h,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d\n",
                profile_job,multiplier_ordinal,multiplier_trace_cycle,`MUL.state,
                `MUL.group_q,`MUL.src_re,aligned,`MUL.partial_write_increment,
                $countones(multiplier_rmw),unique_words,unique_words==0 ? 0:high_word-low_word,
                `MUL.window_retire,`MUL.window_output_valid,`MUL.early_tail,`MUL.early_issue);
          end
        end
        if (done) $fflush(multiplier_trace_fd);
    end
    `undef MUL
`endif
`ifdef HQC_MEM_TRACE
    integer memory_trace_fd;
    string memory_trace_path;
    logic [14:0] committed_indices [0:127];
    logic [127:0] committed_valid;
    integer commit_checks;
    initial begin
        if (!$value$plusargs("MEMORY_TRACE_CSV=%s", memory_trace_path))
            $fatal(1, "HQC_MEM_TRACE requires MEMORY_TRACE_CSV");
        memory_trace_fd = $fopen(memory_trace_path, "w");
        if (!memory_trace_fd) $fatal(1, "cannot open memory trace");
        $fwrite(memory_trace_fd, "%s", {"job,mode,cycle,state,mul_busy,mul_bank_mask,",
            "scalar_rd,scalar_wr,aux_rd,compare_req,compare_owner_block,",
            "compare_slot_block,copy_state,copy_reads,copy_writes,",
            "replay_blocks_encoder,h_write_blocks_replay\n"});
    end
    // Compare finalized sampler commits with the existing copy, never raw S2 writes.
    always @(posedge clk) begin
        if (!rst_n || `SEQ.samp_start_q) committed_valid <= '0;
        else if (`SEQ.u_sampler.bitmap_accept && `SEQ.u_sampler.sample_we) begin
            committed_indices[`SEQ.u_sampler.sample_waddr] <= `SEQ.u_sampler.sample_wdata;
            committed_valid[`SEQ.u_sampler.sample_waddr] <= 1'b1;
        end
        if (!rst_n || `SEQ.start_accept) commit_checks = 0;
        else begin
            for (int lane=0; lane<4; lane++) if (`SEQ.y_idx_we[lane]) begin
                if (committed_valid[`SEQ.y_idx_waddr[lane]] !== 1'b1 ||
                    committed_indices[`SEQ.y_idx_waddr[lane]] !== `SEQ.y_idx_wdata[lane])
                    $fatal(1, "Finalized sampler index differs from copy at address %0d",
                        `SEQ.y_idx_waddr[lane]);
                commit_checks++;
            end
        end
    end
`endif
    initial begin
        if (!$value$plusargs("PROFILE_CSV=%s", profile_path))
            $fatal(1, "HQC_PROFILE requires PROFILE_CSV");
        profile_fd = $fopen(profile_path, "w");
        if (!profile_fd) $fatal(1, "cannot open profile CSV");
        $fwrite(profile_fd, "job,mode,kind,id,cycles\n");
    end
    always @(posedge clk) begin
        if (!rst_n) profile_active = 0;
        else if (`SEQ.start_accept) begin
            profile_active = 1;
            profile_mode = mode;
            profile_cycles = 0; profile_sp = 0; profile_samp = 0;
            profile_mul = 0; profile_codec = 0; profile_overlap = 0;
            profile_idle = 0; profile_msg = 0; profile_random = 0;
            profile_seq_rd = 0; profile_seq_wr = 0; profile_mul_rd = 0;
            profile_result = 0; profile_sq_stall = 0; profile_rand_stall = 0;
            profile_codec_aux = 0;
            for (int i = 0; i < 64; i++) profile_states[i] = 0;
            foreach (profile_state_sq[i]) begin
                profile_state_sq[i] = 0;
                profile_state_random[i] = 0;
                profile_state_mul[i] = 0;
            end
            foreach (profile_dec_codec[i]) profile_dec_codec[i] = 0;
            foreach (profile_dec_rm[i]) profile_dec_rm[i] = 0;
            foreach (profile_dec_rs[i]) profile_dec_rs[i] = 0;
            foreach (profile_dec_rs_vector[i]) profile_dec_rs_vector[i] = 0;
            profile_dec_input_stall = 0;
        end else if (profile_active) begin
            profile_cycles++;
`ifdef HQC_MEM_TRACE
            $fwrite(memory_trace_fd, "%0d,%0d,%0d,%0d,%0d,%02h,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d\n",
                profile_job, profile_mode, profile_cycles, `SEQ.state_q,
                `SEQ.mul_busy, `SEQ.u_mem.store_mul_re, `SEQ.u_mem.seq_accept,
                `SEQ.u_mem.seq_allowed && `SEQ.mem_seq_we, `SEQ.u_mem.compare_accept,
                `SEQ.mem_compare_re, `SEQ.mem_compare_re && !`SEQ.u_mem.compare_allowed,
                `SEQ.mem_compare_re && `SEQ.u_mem.compare_allowed && `SEQ.u_mem.compare_collision,
                `SEQ.copy_state, `SEQ.copy_state ? $countones(`SEQ.samp_idx_re) : 0,
                $countones(`SEQ.y_idx_we),
                `SEQ.rng_mem_re && `SEQ.codec_out_valid && !`SEQ.codec_out_ready &&
                    (`SEQ.state_q == `SEQ.EC_R2_SAMPLE || `SEQ.state_q == `SEQ.EC_H_RUN),
                `SEQ.rng_replay_enable && !`SEQ.rng_scalar_ready);
            if (done) begin
                $fflush(memory_trace_fd);
                $display("SIM COVERAGE: FINALIZED INDEX SHADOW %0d", commit_checks);
            end
`endif
            profile_states[`SEQ.state_q]++;
            profile_state_sq[`SEQ.state_q] += int'(`SEQ.sp_sq_valid && `SEQ.sp_sq_ready);
            profile_state_random[`SEQ.state_q] += int'(`SEQ.samp_rand_valid && `SEQ.samp_rand_ready);
            profile_state_mul[`SEQ.state_q] += int'(`SEQ.mul_busy);
            if (`SEQ.state_q == `SEQ.DC_CODEC_FEED) begin
`ifndef HQC_CODEC_HYBRID
                profile_dec_codec[`SEQ.u_codec.state_q]++;
                if (`SEQ.u_codec.rm_busy) profile_dec_rm[`SEQ.u_codec.u_rm.state_q]++;
                if (`SEQ.u_codec.rs_busy) profile_dec_rs[`SEQ.u_codec.u_rs.state_q]++;
                if (`SEQ.u_codec.u_rs.state_q == `SEQ.u_codec.u_rs.VECTOR_RUN)
                    profile_dec_rs_vector[`SEQ.u_codec.u_rs.vector_q]++;
`endif
                profile_dec_input_stall += int'(`SEQ.codec_in_ready && !`SEQ.dec_codec_payload_valid);
            end
            profile_mask = int'(`SEQ.sp_busy) + int'(`SEQ.samp_busy) +
                           int'(`SEQ.mul_busy) + int'(`SEQ.codec_busy);
            profile_sp += int'(`SEQ.sp_busy);
            profile_samp += int'(`SEQ.samp_busy);
            profile_mul += int'(`SEQ.mul_busy);
            profile_codec += int'(`SEQ.codec_busy);
            profile_overlap += int'(profile_mask > 1);
            profile_idle += int'(profile_mask == 0);
            profile_msg += int'(`SEQ.msg_valid && `SEQ.msg_ready);
            profile_random += int'(`SEQ.samp_rand_valid && `SEQ.samp_rand_ready);
            profile_sq_stall += int'(`SEQ.sp_sq_valid && !`SEQ.sp_sq_ready);
            profile_rand_stall += int'(`SEQ.samp_rand_ready && !`SEQ.samp_rand_valid);
            profile_seq_rd += int'(`SEQ.mem_seq_re);
            profile_codec_aux += int'(`SEQ.dc_hj_codec_q &&
                `SEQ.state_q == `SEQ.DC_CODEC_FEED && `SEQ.mem_compare_re);
            profile_seq_wr += int'(`SEQ.mem_seq_we);
            profile_mul_rd += int'(|`SEQ.mem_mul_re);
            profile_result += int'(`SEQ.mul_result_we);
            if (done) begin
                $fwrite(profile_fd, "%0d,%0d,total,core,%0d\n", profile_job, profile_mode, profile_cycles);
                $fwrite(profile_fd, "%0d,%0d,engine,sponge,%0d\n", profile_job, profile_mode, profile_sp);
                $fwrite(profile_fd, "%0d,%0d,engine,sampler,%0d\n", profile_job, profile_mode, profile_samp);
                $fwrite(profile_fd, "%0d,%0d,engine,multiplier,%0d\n", profile_job, profile_mode, profile_mul);
                $fwrite(profile_fd, "%0d,%0d,engine,codec,%0d\n", profile_job, profile_mode, profile_codec);
                $fwrite(profile_fd, "%0d,%0d,engine,overlap,%0d\n", profile_job, profile_mode, profile_overlap);
                $fwrite(profile_fd, "%0d,%0d,engine,none_busy,%0d\n", profile_job, profile_mode, profile_idle);
                $fwrite(profile_fd, "%0d,%0d,transfer,message,%0d\n", profile_job, profile_mode, profile_msg);
                $fwrite(profile_fd, "%0d,%0d,transfer,random,%0d\n", profile_job, profile_mode, profile_random);
                $fwrite(profile_fd, "%0d,%0d,transfer,seq_read,%0d\n", profile_job, profile_mode, profile_seq_rd);
                $fwrite(profile_fd, "%0d,%0d,transfer,codec_aux_read,%0d\n", profile_job, profile_mode, profile_codec_aux);
                $fwrite(profile_fd, "%0d,%0d,transfer,seq_write,%0d\n", profile_job, profile_mode, profile_seq_wr);
                $fwrite(profile_fd, "%0d,%0d,transfer,mul_read,%0d\n", profile_job, profile_mode, profile_mul_rd);
                $fwrite(profile_fd, "%0d,%0d,transfer,result_write,%0d\n", profile_job, profile_mode, profile_result);
                $fwrite(profile_fd, "%0d,%0d,stall,squeeze_backpressure,%0d\n", profile_job, profile_mode, profile_sq_stall);
                $fwrite(profile_fd, "%0d,%0d,stall,random_starved,%0d\n", profile_job, profile_mode, profile_rand_stall);
                for (int i = 0; i < 64; i++) begin
                    $fwrite(profile_fd, "%0d,%0d,state,%0d,%0d\n", profile_job, profile_mode, i, profile_states[i]);
                    if (profile_state_sq[i])
                        $fwrite(profile_fd, "%0d,%0d,state_squeeze,%0d,%0d\n", profile_job, profile_mode, i, profile_state_sq[i]);
                    if (profile_state_random[i])
                        $fwrite(profile_fd, "%0d,%0d,state_sampler_in,%0d,%0d\n", profile_job, profile_mode, i, profile_state_random[i]);
                    if (profile_state_mul[i])
                        $fwrite(profile_fd, "%0d,%0d,state_multiplier_busy,%0d,%0d\n", profile_job, profile_mode, i, profile_state_mul[i]);
                end
                foreach (profile_dec_codec[i])
                    $fwrite(profile_fd, "%0d,%0d,decode_codec,%0d,%0d\n", profile_job, profile_mode, i, profile_dec_codec[i]);
                foreach (profile_dec_rm[i])
                    $fwrite(profile_fd, "%0d,%0d,decode_rm,%0d,%0d\n", profile_job, profile_mode, i, profile_dec_rm[i]);
                foreach (profile_dec_rs[i])
                    $fwrite(profile_fd, "%0d,%0d,decode_rs,%0d,%0d\n", profile_job, profile_mode, i, profile_dec_rs[i]);
                foreach (profile_dec_rs_vector[i])
                    $fwrite(profile_fd, "%0d,%0d,decode_rs_vector,%0d,%0d\n", profile_job, profile_mode, i, profile_dec_rs_vector[i]);
                $fwrite(profile_fd, "%0d,%0d,decode_stall,input,%0d\n", profile_job, profile_mode, profile_dec_input_stall);
                $fflush(profile_fd);
                profile_job++;
                profile_active = 0;
            end
        end
    end
    `undef SEQ
`endif

    // read one output word: pick vector (0=s,1=u,2=v), drive addr, sample the
    // registered bank read one cycle later. Only valid while the engine is idle.
    task automatic read_vec(input [1:0] vec, input [9:0] addr, output [63:0] data);
        rd_vec = vec; rd_addr = addr;
        @(posedge clk);          // addr sampled into the bank read
        @(negedge clk);          // seq_rdata (=rd_data) settled
        if (rd_valid !== 1'b1) $fatal(1, "missing one-cycle result vector=%0d address=%0d", vec, addr);
        data = rd_data;
    endtask

    task automatic send_key_word(input [63:0] data, input logic last);
        @(negedge clk);
        key_data = data; key_last = last; key_valid = 1'b1;
        do @(posedge clk); while (!key_ready);
        @(negedge clk);
        key_valid = 1'b0; key_last = 1'b0;
    endtask

    task automatic send_ct_word(input [63:0] data, input logic last);
        @(negedge clk);
        ct_data = data; ct_last = last; ct_valid = 1'b1;
        do @(posedge clk); while (!ct_ready);
        @(negedge clk);
        ct_valid = 1'b0; ct_last = 1'b0;
    endtask

    // A valid start owns the idle memory port. Present a conflicting first beat
    // from the next object and require backpressure on that same cycle.
    task automatic start_with_key_collision(input mode_e launch_mode);
        @(negedge clk);
        mode = launch_mode; start = 1'b1;
        key_data = 64'hdeaddeaddeaddead; key_last = 1'b0; key_valid = 1'b1;
        #1;
        if (key_ready !== 1'b0) begin
            $display("MISMATCH key_ready high during accepted start");
            $fatal(1);
        end
        @(posedge clk);
        @(negedge clk);
        start = 1'b0; key_valid = 1'b0;
    endtask

    task automatic start_with_ct_collision(input mode_e launch_mode);
        @(negedge clk);
        mode = launch_mode; start = 1'b1;
        ct_data = 64'hbad0bad0bad0bad0; ct_last = 1'b0; ct_valid = 1'b1;
        #1;
        if (ct_ready !== 1'b0) begin
            $display("MISMATCH ct_ready high during accepted start");
            $fatal(1);
        end
        @(posedge clk);
        @(negedge clk);
        start = 1'b0; ct_valid = 1'b0;
    endtask

`ifdef GATE_SIM
    // gate netlist: parameters are baked in (module renamed to hqc_kem_top), no #()
    hqc_kem_top dut(
        .clk,.rst_n,.start,.mode,.seed,.seed_ek_in,.m_in,.salt_in,
        .seed_dk_in,.sigma_in,.key_data,.key_valid,.key_ready,.key_last,
        .ct_data,.ct_valid,.ct_ready,.ct_last,.seed_ek,.seed_dk,
        .rd_vec,.rd_addr,.rd_data,.rd_valid,.k_out,.busy,.done);
`else
    hqc_kem_top #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W),.OMEGA(OMEGA),
                  .N1(N1),.K(K),.N2(N2),.MULT(MULT),.OMEGA_R(OMEGA_R),.OMEGA_E(OMEGA_E),.P(P)) dut(
        .clk,.rst_n,.start,.mode,.seed,.seed_ek_in,.m_in,.salt_in,
        .seed_dk_in,.sigma_in,.key_data,.key_valid,.key_ready,.key_last,
        .ct_data,.ct_valid,.ct_ready,.ct_last,.seed_ek,.seed_dk,
        .rd_vec,.rd_addr,.rd_data,.rd_valid,.k_out,.busy,.done);
`endif

    localparam int U_BYTES  = (N+7)/8;
    localparam int V_BYTES  = (N1*N2)/8;
    localparam int CT_BYTES = U_BYTES + V_BYTES + 16;
    localparam int CT_WORDS = (CT_BYTES+7)/8;

    // keygen golden
    logic [63:0] sw[0:3], eke[0:3], dke[0:3], se[0:NWORDS-1];
    // encaps golden
    logic [63:0] esw[0:3], esm[0:NWORDS-1], emw[0:1], esa[0:1];
    logic [63:0] ue[0:NWORDS-1], ve[0:N1N2W-1], kw[0:3];
    // decaps golden
    logic [63:0] deke[0:3], dse[0:NWORDS-1], ddke[0:3], dsig[0:1];
    logic [63:0] due[0:NWORDS-1], dve[0:N1N2W-1], dsae[0:1], dKe[0:3];
    logic [63:0] rdue[0:NWORDS-1], rdve[0:N1N2W-1], rdKe[0:3];
    logic [63:0] dct[0:CT_WORDS-1], rdct[0:CT_WORDS-1];
    integer i, errors, cyc, kgcyc, encyc, dccyc, rejcyc;
    integer run_reject, use_serialized_ct, key_differs;
    string vec_dir;

    // Serialize the exact HQC cKEM byte string u || v || salt. The source .mem
    // arrays are independently 64-bit aligned, while v starts one byte into
    // ciphertext beat 276, so this packing deliberately crosses that boundary.
    task automatic load_ciphertext(input logic use_reject, input logic final_last);
        integer beat, lane, byte_pos, field_pos;
        logic [63:0] packed_word, source_word;
        begin
            for (beat=0; beat<CT_WORDS; beat=beat+1) begin
                if (use_serialized_ct) begin
                    packed_word = use_reject ? rdct[beat] : dct[beat];
                end else begin
                    packed_word = '0;
                    for (lane=0; lane<8; lane=lane+1) begin
                        byte_pos = beat*8 + lane;
                        if (byte_pos < U_BYTES) begin
                            source_word = use_reject ? rdue[byte_pos/8] : due[byte_pos/8];
                            packed_word[8*lane +: 8] = source_word[8*(byte_pos%8) +: 8];
                        end else if (byte_pos < U_BYTES+V_BYTES) begin
                            field_pos = byte_pos-U_BYTES;
                            source_word = use_reject ? rdve[field_pos/8] : dve[field_pos/8];
                            packed_word[8*lane +: 8] = source_word[8*(field_pos%8) +: 8];
                        end else if (byte_pos < CT_BYTES) begin
                            field_pos = byte_pos-U_BYTES-V_BYTES;
                            source_word = dsae[field_pos/8];
                            packed_word[8*lane +: 8] = source_word[8*(field_pos%8) +: 8];
                        end
                    end
                end
                send_ct_word(packed_word, final_last && beat == CT_WORDS-1);
            end
        end
    endtask

    initial begin
        vec_dir = "../tb/vectors";
        run_reject = 0;
        use_serialized_ct = 0;
        void'($value$plusargs("VEC_DIR=%s", vec_dir));
        run_reject = $test$plusargs("RUN_REJECT");
        use_serialized_ct = $test$plusargs("USE_SERIALIZED_CT");

        // ---------------- load golden vectors ----------------
        $readmemh($sformatf("%s/kgseed.mem",vec_dir),sw);
        $readmemh($sformatf("%s/kgseedek.mem",vec_dir),eke);
        $readmemh($sformatf("%s/kgseeddk.mem",vec_dir),dke);
        $readmemh($sformatf("%s/kgs.mem",vec_dir),se);
        $display("SIM CONFIG: VEC_DIR=%s RUN_REJECT=%0d USE_SERIALIZED_CT=%0d KGS0=%016h",
                 vec_dir, run_reject, use_serialized_ct, se[0]);
        $readmemh($sformatf("%s/ekseed.mem",vec_dir),esw);
        $readmemh($sformatf("%s/eks.mem",vec_dir),esm);
        $readmemh($sformatf("%s/ekm.mem",vec_dir),emw);
        $readmemh($sformatf("%s/eksalt.mem",vec_dir),esa);
        $readmemh($sformatf("%s/eku.mem",vec_dir),ue);
        $readmemh($sformatf("%s/ekv.mem",vec_dir),ve);
        $readmemh($sformatf("%s/ekK.mem",vec_dir),kw);

        for(i=0;i<4;i++) seed[64*i+:64]=sw[i];
        for(i=0;i<4;i++) seed_ek_in[64*i+:64]=esw[i];
        for(i=0;i<2;i++) begin m_in[64*i+:64]=emw[i]; salt_in[64*i+:64]=esa[i]; end

        // ---------------- reset ----------------
        rd_vec=0; rd_addr=0;
        key_data=0; key_valid=0; key_last=0;
        ct_data=0; ct_valid=0; ct_last=0;
        rst_n=0; start=0; mode=KEYGEN; repeat(4)@(posedge clk); rst_n=1; @(posedge clk);
        wait_vectors_ready();

        // Ciphertext wins if both semantic streams are offered together. Reset
        // after the probe so its accepted word cannot affect the KEM tests.
        @(negedge clk);
        key_valid=1; ct_valid=1;
        #1;
        if (ct_ready !== 1'b1 || key_ready !== 1'b0) begin
            $display("MISMATCH simultaneous stream arbitration");
            $fatal(1);
        end
        @(posedge clk); @(negedge clk);
        key_valid=0; ct_valid=0;
        rst_n=0; repeat(2)@(posedge clk); @(negedge clk); rst_n=1;
        wait_vectors_ready();

        // A premature key last must not mark a partial public key as usable.
        send_key_word(64'h0123456789abcdef, 1'b1);
        @(negedge clk); mode=ENCAPS; start=1'b1; @(posedge clk); @(negedge clk);
        start=1'b0;
        if (busy !== 1'b0) begin
            $display("MISMATCH encaps accepted truncated public key");
            $fatal(1);
        end
        rst_n=0; repeat(2)@(posedge clk); @(negedge clk); rst_n=1;
        wait_vectors_ready();

        // ================= sub-test 1 : KEYGEN =================
        mode=KEYGEN; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>=5850) begin $display("MISMATCH keygen timeout"); $fatal(1); end end
        kgcyc=cyc;
        errors=0;
`ifdef HQC_HOST_WRITE_PIPE
        read_vec(2'd0, 10'(NWORDS-1), rdw);
        if (rdw !== se[NWORDS-1]) $fatal(1, "done before final s write committed");
`endif
        for(i=0;i<4;i++) if(seed_ek[64*i+:64]!==eke[i]) begin $display("MISMATCH seed_ek %0d got %016h exp %016h",i,seed_ek[64*i+:64],eke[i]); errors++; end
        for(i=0;i<4;i++) if(seed_dk[64*i+:64]!==dke[i]) begin $display("MISMATCH seed_dk %0d got %016h exp %016h",i,seed_dk[64*i+:64],dke[i]); errors++; end
        for(i=0;i<NWORDS;i++) begin read_vec(2'd0,i[9:0],rdw); if(rdw!==se[i]) begin if(errors<8)$display("MISMATCH s %0d got %016h exp %016h",i,rdw,se[i]); errors++; end end
        if(errors!=0) begin $display("MISMATCH: %0d (keygen)",errors); $fatal(1); end
        $display("SIM RESULT: ALL TESTS PASSED  (keygen cycles=%0d)",kgcyc);

        // wait for the engine to settle back to idle
        repeat(3)@(posedge clk);

        // ================= sub-test 2 : ENCAPS =================
        // A full-length key without last is also incomplete.
        for(i=0;i<NWORDS;i++) send_key_word(esm[i], 1'b0);
        @(negedge clk); mode=ENCAPS; start=1'b1; @(posedge clk); @(negedge clk);
        start=1'b0;
        if (busy !== 1'b0) begin
            $display("MISMATCH encaps accepted public key without last");
            $fatal(1);
        end
        for(i=0;i<NWORDS;i++) send_key_word(esm[i], i==NWORDS-1);
        start_with_key_collision(ENCAPS);
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>=12300) begin
            $display("MISMATCH encaps timeout state=%0d beat=%0d issue=%0d cur=%0b next=%0b pend=%0b memv=%0b msgv=%0b msgr=%0b",
                     dut.u_fast_core.u_seq.state_q, dut.u_fast_core.u_seq.enc_msg_beat_q,
                     dut.u_fast_core.u_seq.hh_issue_count_q, dut.u_fast_core.u_seq.hh_buf_valid_q,
                     dut.u_fast_core.u_seq.hh_next_valid_q, dut.u_fast_core.u_seq.hh_read_pending_q,
                     dut.u_fast_core.u_seq.mem_seq_rvalid, dut.u_fast_core.u_seq.msg_valid,
                     dut.u_fast_core.u_seq.msg_ready);
            $fatal(1);
        end end
        encyc=cyc;
        errors=0;
`ifdef HQC_HOST_WRITE_PIPE
        read_vec(2'd2, 10'(N1N2W-1), rdw);
        if (rdw !== ve[N1N2W-1]) $fatal(1, "done before final v write committed");
`endif
        for(i=0;i<NWORDS;i++) begin read_vec(2'd1,i[9:0],rdw); if(rdw!==ue[i]) begin if(errors<4)$display("MISMATCH u %0d got %016h exp %016h",i,rdw,ue[i]); errors++; end end
        for(i=0;i<N1N2W;i++) begin read_vec(2'd2,i[9:0],rdw); if(rdw!==ve[i]) begin if(errors<8)$display("MISMATCH v %0d got %016h exp %016h",i,rdw,ve[i]); errors++; end end
        // Switch logical vectors on consecutive clocks, including S/U tail
        // masks and both halves at the packed region boundaries.
        for (i=0; i<2; i++) begin
            read_vec(2'd0, 10'(275+i), rdw); if (rdw !== se[275+i]) errors++;
            read_vec(2'd1, 10'(275+i), rdw); if (rdw !== ue[275+i]) errors++;
            read_vec(2'd2, 10'(274+i), rdw); if (rdw !== ve[274+i]) errors++;
            read_vec(2'd0, 10'(i), rdw); if (rdw !== se[i]) errors++;
            read_vec(2'd1, 10'(i), rdw); if (rdw !== ue[i]) errors++;
            read_vec(2'd2, 10'(i), rdw); if (rdw !== ve[i]) errors++;
        end
        for(i=0;i<4;i++) if(k_out[64*i+:64]!==kw[i]) begin if(errors<12)$display("MISMATCH K %0d got %016h exp %016h",i,k_out[64*i+:64],kw[i]); errors++; end
        if(errors!=0) begin $display("MISMATCH: %0d (encaps)",errors); $fatal(1); end
        $display("SIM RESULT: ALL TESTS PASSED  (encaps cycles=%0d)",encyc);

        // wait for the engine to settle back to idle
        repeat(3)@(posedge clk);

        // ================= sub-test 3 : DECAPS =================
        $readmemh($sformatf("%s/dseedek.mem",vec_dir),deke); $readmemh($sformatf("%s/ds.mem",vec_dir),dse);
        $readmemh($sformatf("%s/dseeddk.mem",vec_dir),ddke); $readmemh($sformatf("%s/dsigma.mem",vec_dir),dsig);
        $readmemh($sformatf("%s/du.mem",vec_dir),due);       $readmemh($sformatf("%s/dv.mem",vec_dir),dve);
        $readmemh($sformatf("%s/dsalt.mem",vec_dir),dsae);   $readmemh($sformatf("%s/dK.mem",vec_dir),dKe);
        if(use_serialized_ct) $readmemh($sformatf("%s/dct.mem",vec_dir),dct);
        for(i=0;i<4;i++) begin seed_ek_in[64*i+:64]=deke[i]; seed_dk_in[64*i+:64]=ddke[i]; end
        for(i=0;i<2;i++) begin sigma_in[64*i+:64]=dsig[i]; salt_in[64*i+:64]='1; end
        for(i=0;i<NWORDS;i++) send_key_word(dse[i], i==NWORDS-1);
        // An early last leaves ct_loaded clear and must not launch decapsulation.
        send_ct_word(64'h0123456789abcdef, 1'b1);
        @(negedge clk); mode=DECAPS; start=1'b1; @(posedge clk); @(negedge clk);
        start=1'b0;
        if (busy !== 1'b0) begin
            $display("MISMATCH decaps accepted truncated ciphertext");
            $fatal(1);
        end
        load_ciphertext(1'b0, 1'b0);
        @(negedge clk); mode=DECAPS; start=1'b1; @(posedge clk); @(negedge clk);
        start=1'b0;
        if (busy !== 1'b0) begin
            $display("MISMATCH decaps accepted ciphertext without last");
            $fatal(1);
        end
        load_ciphertext(1'b0, 1'b1);

        start_with_ct_collision(DECAPS);
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>=19200) begin $display("MISMATCH decaps timeout state=%0d",dut.u_fast_core.u_seq.state_q); $fatal(1); end end
        dccyc=cyc;
        errors=0;
        for(i=0;i<4;i++) if(k_out[64*i+:64]!==dKe[i]) begin $display("MISMATCH dK %0d got %016h exp %016h",i,k_out[64*i+:64],dKe[i]); errors++; end
`ifdef HQC_STREAM_FO_V
        for(i=0;i<N1N2W;i++) begin
            read_vec(2'd2, i[9:0], rdw);
            if (rdw !== dve[i]) $fatal(1, "regenerated v readback mismatch at %0d", i);
        end
`endif
        if(errors!=0) begin $display("MISMATCH: %0d (decaps)",errors); $fatal(1); end
        $display("SIM RESULT: ALL TESTS PASSED  (decaps cycles=%0d)",dccyc);

        if(run_reject) begin
            // The C oracle flips one ciphertext bit and computes the implicit-
            // rejection key from sigma and the received ciphertext.
            repeat(3)@(posedge clk);
            $readmemh($sformatf("%s/rdu.mem",vec_dir),rdue);
            $readmemh($sformatf("%s/rdv.mem",vec_dir),rdve);
            if(use_serialized_ct) $readmemh($sformatf("%s/rdct.mem",vec_dir),rdct);
            $readmemh($sformatf("%s/rdK.mem",vec_dir),rdKe);
            for(i=0;i<NWORDS;i++) send_key_word(dse[i], i==NWORDS-1);
            load_ciphertext(1'b1, 1'b1);

            start_with_ct_collision(DECAPS);
            cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>=19200) begin $display("MISMATCH FO reject timeout state=%0d",dut.u_fast_core.u_seq.state_q); $fatal(1); end end
            rejcyc=cyc;
            errors=0;
            key_differs=0;
            for(i=0;i<4;i++) begin
                if(k_out[64*i+:64]!==rdKe[i]) begin $display("MISMATCH reject K %0d got %016h exp %016h",i,k_out[64*i+:64],rdKe[i]); errors++; end
                if(rdKe[i]!==dKe[i]) key_differs=1;
            end
            if(!key_differs) begin $display("MISMATCH reject K equals valid K"); errors++; end
            if(errors!=0) begin $display("MISMATCH: %0d (FO reject)",errors); $fatal(1); end
            $display("SIM RESULT: FO REJECT PASSED  (decaps cycles=%0d)",rejcyc);
        end

        $finish;
    end
endmodule
