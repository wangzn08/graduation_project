`timescale 1ns/1ps
module tb_hqc51_encaps;
    // Encodings of the corresponding sequencer enum in docs/source.json.
    localparam logic [6:0] SEQ_ST_DONE = 7'd17;
    localparam logic [6:0] SEQ_EC_U_XOR_WRITE = 7'd39;
    localparam logic [6:0] SEQ_EC_V_XOR_WRITE = 7'd47;
    localparam logic [6:0] SEQ_EC_RNG_PREFILL = 7'd63;

    import hqc_kem_pkg::*;
    logic clk=0, rst_n=0, start=0, key_valid=0, key_last=0;
    always #(6.667/2) clk=~clk;
    logic [255:0] seed_ek_in;
    logic [127:0] m_in, salt_in;
    logic [63:0] key_data; logic ct_valid=0; int stalls=0;
    logic [9:0] rd_addr='1;
    logic [1:0] rd_vec=1;
    wire [255:0] k_out;
    wire [63:0] rd_data;
    wire key_ready, ct_ready, rd_valid, busy, done;
    hqc_kem_top dut(
        .clk,.rst_n,.start,.mode(ENCAPS),.seed('0),.seed_ek_in,.m_in,.salt_in,
        .seed_dk_in('0),.sigma_in('0),.key_data,.key_valid,.key_ready,.key_last,
        .ct_data('0),.ct_valid(ct_valid),.ct_ready,.ct_last(1'b0),.seed_ek(),.seed_dk(),
        .rd_vec,.rd_addr,.rd_data,.rd_valid,.k_out,.busy,.done);

    logic [7:0] pk[2241], ct[4433], m[16], salt[16], key[32], hh[32], theta[32];
    logic [7:0] random_bytes[912], r2[152];
    int raw_words, committed;
    int mul_clocks, sample_clocks, overlap_clocks;
    int prefill_clocks, u_write_clocks, v_write_clocks;
    int profile_age, support_start_age[3];
    bit profile;
`ifdef HQC51_ENCAPS_DEADLINE
    bit late_commit=$test$plusargs("late_commit");
    bit same_public_key=$test$plusargs("same_public_key");
    logic [11:0] control_trace[0:4999];
    logic [55:0] access_trace[0:4999];
`endif
    string vectors, base;
    int count, minimum=10000, maximum=0;
    `define SEQ dut.u_fast_core.u_seq
`ifdef HQC51_KEM_RELEASE
    bit stress_support2=$test$plusargs("stress_support2");
    bit stress_ones;
    wire [63:0] stress_word={64{stress_ones}};
    int stress_commits[3];
    function automatic int stress_index(input int slot);
        return stress_ones && slot==75 ? 17668 : slot;
    endfunction
    initial if (stress_support2) forever begin
        wait (rst_n && `SEQ.state_q==SEQ_EC_RNG_PREFILL);
        force `SEQ.u_rng_replay.capture_data=stress_word;
        wait (`SEQ.state_q!=SEQ_EC_RNG_PREFILL);
        release `SEQ.u_rng_replay.capture_data;
    end
    always @(posedge clk) if (stress_support2 && rst_n) begin
        if (start) foreach (stress_commits[j]) stress_commits[j]=0;
        if (`SEQ.final_idx_valid) begin
            int support_id, address;
            support_id=int'(`SEQ.support_id_q);
            address=int'(`SEQ.final_idx_addr);
            if (support_id>=3 || address != 75-stress_commits[support_id] ||
                `SEQ.final_idx_data !== 15'(stress_index(address)))
                $fatal(1,"Synthetic Support2 index mismatch support=%0d address=%0d",support_id,address);
            stress_commits[support_id]++;
        end
    end
`else
    localparam bit stress_support2=1'b0;
`endif
    always @(posedge clk) begin
        if (start) begin
            raw_words=0; committed=0;
            mul_clocks=0; sample_clocks=0; overlap_clocks=0;
            prefill_clocks=0; u_write_clocks=0; v_write_clocks=0;
            profile_age=0;
            foreach (support_start_age[j]) support_start_age[j]=-1;
        end else if (profile && busy) begin
            profile_age++;
            if (`SEQ.samp_start_q && `SEQ.support_id_q<3)
                support_start_age[`SEQ.support_id_q]=profile_age;
            if (`SEQ.samp_done && `SEQ.support_id_q<3)
                $display("ENC_SUPPORT2_PHASE id=%0d start=%0d done=%0d",
                         `SEQ.support_id_q,support_start_age[`SEQ.support_id_q],profile_age);
            if (`SEQ.mul_busy) mul_clocks++;
            if (`SEQ.samp_busy) sample_clocks++;
            if (`SEQ.mul_busy && `SEQ.samp_busy) overlap_clocks++;
            if (`SEQ.state_q == SEQ_EC_RNG_PREFILL) prefill_clocks++;
            if (`SEQ.state_q == SEQ_EC_U_XOR_WRITE) u_write_clocks++;
            if (`SEQ.state_q == SEQ_EC_V_XOR_WRITE) v_write_clocks++;
        end
        if (`SEQ.raw_random_fire) begin
            if (raw_words>=114) $fatal(1,"Unexpected replay word %0d",raw_words);
            for (int b=0;b<8;b++)
                if (`SEQ.raw_random_word[8*b +:8] !== random_bytes[8*raw_words+b])
                    $fatal(1,"Random replay mismatch word=%0d byte=%0d",raw_words,b);
            raw_words++;
        end
        if (`SEQ.direct_index_we) begin
            int a;
            a=int'(`SEQ.direct_index_waddr);
            if (a>=76 || 16'(`SEQ.direct_index_wdata) !== {r2[2*a+1],r2[2*a]})
                $fatal(1,"r2 index mismatch addr=%0d got=%0d exp=%0d",a,`SEQ.direct_index_wdata,{r2[2*a+1],r2[2*a]});
            committed++;
        end
    end
    initial begin
        profile=$test$plusargs("profile");
        if (!$value$plusargs("vectors=%s",vectors)) $fatal(1,"Missing vectors");
        if (!$value$plusargs("cases=%d",count)) count=100;
        if (count<1 || count>100) $fatal(1,"Invalid test count");
        if (stress_support2 && count!=2) $fatal(1,"Support2 stress requires exactly two cases");
`ifdef HQC51_ENCAPS_DEADLINE
        if (same_public_key && count!=2) $fatal(1,"Twin Encaps requires exactly two cases");
`endif
        repeat (5) @(negedge clk);
        rst_n=1;
        wait (dut.u_fast_core.u_seq.vectors_ready);
        @(negedge clk);
        for (int i=0;i<count;i++) begin
            int cycles, first_visible_key;
`ifdef HQC51_ENCAPS_DEADLINE
            int commit_edge, first_access_difference;
            logic [11:0] control_now;
            logic [55:0] access_now;
            string key_base;
`endif
            logic [63:0] expected;
            base=$sformatf("%s/case_%0d%0d%0d",vectors,i/100,i/10%10,i%10);
            if (stress_support2) base={vectors,"/case_000"};
`ifdef HQC51_ENCAPS_DEADLINE
            if (same_public_key && i==1) begin
                rst_n=0;
                repeat (5) @(negedge clk);
                rst_n=1;
                wait (`SEQ.vectors_ready);
                @(negedge clk);
            end
            key_base=same_public_key ? {vectors,"/case_000"} : base;
            if (same_public_key && i==1) base={key_base,"_twin"};
`endif
            foreach (pk[j]) pk[j]='x;
            foreach (ct[j]) ct[j]='x;
            foreach (m[j]) begin m[j]='x; salt[j]='x; end
            foreach (key[j]) begin key[j]='x; hh[j]='x; theta[j]='x; end
            foreach (random_bytes[j]) random_bytes[j]='x;
            foreach (r2[j]) r2[j]='x;
`ifdef HQC51_ENCAPS_DEADLINE
            $readmemh({key_base,"_ek.mem"},pk);
`else
            $readmemh({base,"_ek.mem"},pk);
`endif
            $readmemh({base,"_ct.mem"},ct);
            $readmemh({base,"_m.mem"},m);
            $readmemh({base,"_salt.mem"},salt);
            $readmemh({base,"_key.mem"},key);
            $readmemh({base,"_hash_ek.mem"},hh);
            $readmemh({base,"_theta.mem"},theta);
            $readmemh({base,"_support_stream.mem"},random_bytes);
            $readmemh({base,"_r2.mem"},r2);
`ifdef HQC51_KEM_RELEASE
            if (stress_support2) begin
                stress_ones=(i==1);
                foreach (random_bytes[j]) random_bytes[j]={8{stress_ones}};
                for (int j=0;j<76;j++) {r2[2*j+1],r2[2*j]}=16'(stress_index(j));
            end
`endif
            foreach (pk[j]) if ($isunknown(pk[j])) $fatal(1,"Missing public key byte");
            foreach (ct[j]) if ($isunknown(ct[j])) $fatal(1,"Missing ciphertext byte");
            foreach (m[j]) begin
                if ($isunknown({m[j],salt[j]}) || ct[4417+j] !== salt[j]) $fatal(1,"Bad message/salt fixture");
                m_in[8*j +:8]=m[j]; salt_in[8*j +:8]=salt[j];
            end
            foreach (key[j]) begin
                if ($isunknown({key[j],hh[j],theta[j]})) $fatal(1,"Missing encaps hash fixture");
                seed_ek_in[8*j +:8]=pk[j];
            end
            for (int w=0;w<277;w++) begin
                key_valid=0; ct_valid=1;
                do begin @(posedge clk); if(!ct_ready) stalls++; end while(!ct_ready);
                @(negedge clk); ct_valid=0;
                key_data='0;
                for (int b=0;b<8;b++) if (8*w+b<2209) key_data[8*b +:8]=pk[32+8*w+b];
                key_last=w==276;
                key_valid=1;
                do begin
                    @(posedge clk); if(!key_ready) stalls++;
                end while(!key_ready);
                @(negedge clk);
            end
            if(stalls==0) $fatal(1,"No host contention exercised");
            $display("INTERLEAVED HOST stalls=%0d",stalls);
            key_valid=0; key_last=0; start=1;
            @(negedge clk);
            start=0;
            if (!busy) $fatal(1,"Encaps not accepted case=%0d",i);
            cycles=0;
            first_visible_key=-1;
`ifdef HQC51_ENCAPS_DEADLINE
            commit_edge=-1;
            first_access_difference=-1;
            rd_vec=1;
            rd_addr=0;
`endif
            while (!done && cycles<12000) begin
`ifdef HQC51_ENCAPS_DEADLINE
                if ({busy,key_ready,ct_ready,rd_valid,rd_data,k_out} !==
                    {1'b1,3'b0,64'b0,256'b0})
                    $fatal(1,"Encaps port trace changed before release at cycle %0d",cycles);
                if (dut.u_fast_core.u_seq.state_q == SEQ_ST_DONE &&
                    !dut.u_fast_core.u_seq.host_write_pending && commit_edge<0)
                    commit_edge=cycles;
                if ((same_public_key || stress_support2) && cycles<5000) begin
                    control_now={`SEQ.state_q,`SEQ.sp_done,`SEQ.samp_done,`SEQ.mul_done,
                                 `SEQ.codec_done,`SEQ.host_write_pending};
                    access_now[55:48]=`SEQ.mem_mul_re;
                    for (int bank=0;bank<8;bank++)
                        access_now[6*bank+:6]=`SEQ.mem_mul_re[bank] ? `SEQ.mem_mul_row[bank] : 6'd0;
                    if ($isunknown({control_now,access_now}))
                        $fatal(1,"Unknown control or active address in paired Encaps trace");
                    if (i==0) begin
                        control_trace[cycles]=control_now;
                        access_trace[cycles]=access_now;
                    end else begin
                        if (control_trace[cycles] !== control_now)
                            $fatal(1,"Paired Encaps control divergence at cycle %0d",cycles);
                        if (first_access_difference<0 && access_trace[cycles] !== access_now)
                            first_access_difference=cycles;
                    end
                end
                // Exercise the real read interface while the result is sealed.
                rd_vec=cycles[0] ? 2'd1 : 2'd2;
                rd_addr=10'(cycles % 276);
                if (late_commit && cycles==4998) begin
                    $display("ENC_DEADLINE_TEST injected pending write before release");
                    force dut.u_fast_core.u_seq.host_write_pending=1'b1;
                end
`endif
                if (profile && first_visible_key<0 && !$isunknown(k_out) && k_out!='0)
                    first_visible_key=cycles;
                @(negedge clk);
                cycles++;
            end
            if (!done) $fatal(1,"Encaps timeout case=%0d state=%0d",i,dut.u_fast_core.u_seq.state_q);
`ifdef HQC51_ENCAPS_DEADLINE
            if (cycles!=5000 || busy!==1'b0)
                $fatal(1,"Encaps deadline mismatch case=%0d cycles=%0d",i,cycles);
            if (late_commit || commit_edge<0)
                $fatal(1,"Encaps release test missed its commit/release boundary");
            $display("ENC_DEADLINE_TEST case=%0d commit=%0d release=%0d",i,commit_edge,cycles);
            if (same_public_key && i==1)
                $display("ENC_TWIN_TRACE control_equal=1 first_mul_address_or_enable_difference=%0d",
                         first_access_difference);
`ifdef HQC51_KEM_RELEASE
            if (stress_support2) begin
                foreach (stress_commits[j])
                    if (stress_commits[j]!=76) $fatal(1,"Missing synthetic Support2 indices for support %0d",j);
                if (commit_edge!=4958) $fatal(1,"Synthetic Support2 moved commit to %0d",commit_edge);
                $display("ENC_SUPPORT2_STRESS ones=%0b commit=%0d release=%0d index_count=228 first_access_difference=%0d",
                         stress_ones,commit_edge,cycles,first_access_difference);
            end
`endif
`endif
            if (profile) begin
                $display("ENC_PORT_PROFILE case=%0d early_nonzero_key_cycle=%0d done_cycle=%0d",
                         i,first_visible_key,cycles);
                $display("ENC_PROFILE case=%0d total=%0d hash=%0d support=%0d mul_state=%0d other=%0d mul_busy=%0d sample_busy=%0d overlap=%0d prefill=%0d u_write=%0d v_write=%0d",
                    i,cycles,dut.u_fast_core.u_seq.enc_hash_cycles_q,dut.u_fast_core.u_seq.enc_support_cycles_q,
                    dut.u_fast_core.u_seq.enc_mul_cycles_q,dut.u_fast_core.u_seq.enc_vector_cycles_q,
                    mul_clocks,sample_clocks,overlap_clocks,prefill_clocks,u_write_clocks,v_write_clocks);
            end
            if (raw_words!=114 || committed!=76) $fatal(1,"Missing replay words or r2 indices");
            if (cycles<minimum) minimum=cycles;
            if (cycles>maximum) maximum=cycles;
            foreach (key[j]) begin
                if (dut.u_fast_core.u_seq.hash_ek_q[8*j +:8] !== hh[j] ||
                    dut.u_fast_core.u_seq.k_theta_q[256+8*j +:8] !== theta[j] ||
                    k_out[8*j +:8] !== key[j]) $fatal(1,"Encaps hash/key mismatch case=%0d byte=%0d",i,j);
            end
            for (int vector=1;vector<=2;vector++) begin
                rd_vec=2'(vector);
                for (int w=0;w<(vector==1 ? 277 : 276);w++) begin
                    expected='0;
                    for (int b=0;b<8;b++) if (8*w+b<(vector==1 ? 2209 : 2208))
                        expected[8*b +:8]=ct[(vector==1 ? 0 : 2209)+8*w+b];
                    rd_addr=10'(w);
                    @(negedge clk);
                    if (rd_valid !== 1'b1 || (!stress_support2 && rd_data !== expected))
                        $fatal(1,"Encaps mismatch case=%0d vector=%0d word=%0d got=%h expected=%h",i,vector,w,rd_data,expected);
                end
            end
            rd_addr='1;
        end
        if (stress_support2) $display("HQC51 ENCAPS SUPPORT2 STRESS PASS: cases=%0d",count);
        else $display("HQC51 ENCAPS PASS: cases=%0d cycles=%0d..%0d",count,minimum,maximum);
        $finish;
    end
    initial begin #16000000; $fatal(1,"Testbench timeout"); end
    `undef SEQ
endmodule
