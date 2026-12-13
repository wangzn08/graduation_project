`timescale 1ns/1ps

module tb_sampler_fast import hqc_kem_pkg::*; #(
    parameter bit RANGE_PIPELINE = 0
) ();
    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic start = 1'b0;
    samp_e stype = S_SUPPORT1;
    logic [6:0] weight = '0;
    logic [63:0] rand_data = '0;
    logic rand_valid = 1'b0;
    logic rand_last = 1'b0;
    logic rand_ready;
    logic [3:0] idx_re = '0;
    logic [27:0] idx_raddr_flat = '0;
    logic [59:0] idx_rdata_flat;
    logic [3:0] idx_rvalid;
    logic [15:0] rand_bytes_used;
    logic busy;
    logic done;

    logic [63:0] random_words [0:63];
    logic [31:0] expected_idx [0:74];
    int max_support1_cycles = 0;
    int max_support2_cycles = 0;
    logic scan_monitor_valid = 1'b0;
    logic [3:0] previous_state;
    logic [6:0] previous_scan_base;
    logic previous_first_fix_scan;

    always #5 clk = ~clk;

    hqc_sampler_fast #(.RANGE_PIPELINE(RANGE_PIPELINE)) dut (
        .clk,
        .rst_n,
        .start,
        .stype,
        .weight,
        .rand_data,
        .rand_valid,
        .rand_last,
        .rand_ready,
        .idx_re,
        .idx_raddr_flat,
        .idx_rdata_flat,
        .idx_rvalid,
        .rand_bytes_used,
        .busy,
`ifdef HQC_DENSE_SUPPORT
        .dense_re(1'b0),.dense_addr(8'd0),.dense_data(),.dense_valid(),
`endif
        .done
    );

    wire rand_ready_ref,busy_ref,done_ref;
    wire [59:0] idx_rdata_ref;
    wire [3:0] idx_rvalid_ref;
    wire [15:0] rand_bytes_ref;
    hqc_sampler_reference #(.RANGE_PIPELINE(RANGE_PIPELINE)) reference (
        .clk,.rst_n,.start,.stype,.weight,.rand_data,.rand_valid,.rand_last,
        .rand_ready(rand_ready_ref),.idx_re,.idx_raddr_flat,
        .idx_rdata_flat(idx_rdata_ref),.idx_rvalid(idx_rvalid_ref),
        .rand_bytes_used(rand_bytes_ref),.busy(busy_ref),.done(done_ref)
`ifdef HQC_DENSE_SUPPORT
        ,.dense_re(1'b0),.dense_addr(8'd0),.dense_data(),.dense_valid()
`endif
    );
    always @(posedge clk) begin
        #1;
        if(rst_n) begin
            assert({rand_ready,busy,done,rand_bytes_used,idx_rvalid} ===
                   {rand_ready_ref,busy_ref,done_ref,rand_bytes_ref,idx_rvalid_ref})
                else $fatal(1,"Eager/reference cycle-level control mismatch");
            assert(dut.bitmap_valid_q === reference.bitmap_valid_q)
                else $fatal(1,"Eager/reference bitmap word-valid state mismatch");
            for(integer lane=0;lane<4;lane=lane+1)
                if(idx_rvalid[lane])
                    assert(idx_rdata_flat[15*lane+:15] === idx_rdata_ref[15*lane+:15])
                        else $fatal(1,"Eager/reference index mismatch");
        end
    end

    always @(negedge clk) begin
        if (!rst_n) begin
            scan_monitor_valid = 1'b0;
        end else begin
            if (scan_monitor_valid && previous_state == 4'd4 &&
                dut.scan_base_q != previous_scan_base + 7'd14)
                $fatal(1, "SUPPORT1 scan decision fed back into scan_base update");
            if (scan_monitor_valid && previous_state == 4'd9 &&
                dut.scan_base_q != previous_scan_base +
                    (previous_first_fix_scan ? 7'd13 : 7'd14))
                $fatal(1, "SUPPORT2 scan decision fed back into scan_base update");
            scan_monitor_valid = 1'b1;
            previous_state = dut.state_q;
            previous_scan_base = dut.scan_base_q;
            previous_first_fix_scan = dut.first_fix_scan_q;
        end
    end

    function automatic string case_prefix(input int case_id);
        if (case_id < 10)
            case_prefix = $sformatf("case_00%0d", case_id);
        else if (case_id < 100)
            case_prefix = $sformatf("case_0%0d", case_id);
        else
            case_prefix = $sformatf("case_%0d", case_id);
    endfunction

    task automatic require_file(input string path);
        int fd;
        begin
            fd = $fopen(path, "r");
            if (fd == 0)
                $fatal(1, "Cannot open Sampler vector: %s", path);
            $fclose(fd);
        end
    endtask

    task automatic run_case(
        input int case_id,
        input string variant,
        input int case_weight,
        input int stream_words,
        input int stream_bytes
    );
        string base;
        string random_path;
        string expected_path;
        int next_word;
        int cycles;
        int timeout;
        logic rand_fire;
        logic [3:0] request_mask;
        begin
            base = {"../module_vectors/sampler/", case_prefix(case_id), "_", variant};
            random_path = {base, "_random.mem"};
            expected_path = {base, "_expected.mem"};
            require_file(random_path);
            require_file(expected_path);
            $readmemh(random_path, random_words);
            $readmemh(expected_path, expected_idx);

            @(negedge clk);
            stype = (variant == "support2_w75") ? S_SUPPORT2 : S_SUPPORT1;
            weight = case_weight[6:0];
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;

            next_word = 0;
            cycles = 0;
            timeout = 0;
            while (!done && timeout < 5000) begin
                @(negedge clk);
                idx_re = (cycles == 5) ? 4'b0001 : 4'b0000;
                idx_raddr_flat[6:0] = '0;
                if (next_word < stream_words) begin
                    rand_data = random_words[next_word];
                    rand_last = (next_word == stream_words-1);
                    rand_valid = ((cycles % 3) != 0);
                end else begin
                    rand_data = '0;
                    rand_last = 1'b0;
                    rand_valid = 1'b0;
                end
                #1;
                rand_fire = rand_valid && rand_ready;
                @(posedge clk);
                #1;
                if (idx_re != 0 && idx_rvalid != 0)
                    $fatal(1, "Sampler exposed an external read while busy");
                if (rand_fire)
                    next_word++;
                cycles++;
                timeout++;
            end
            rand_valid = 1'b0;
            idx_re = '0;

            if (!done)
                $fatal(1, "Sampler timeout case=%0d variant=%s", case_id, variant);
            if (rand_bytes_used != stream_bytes)
                $fatal(1,
                    "Sampler byte count case=%0d variant=%s got=%0d expected=%0d",
                    case_id, variant, rand_bytes_used, stream_bytes);
            if (stype == S_SUPPORT1 && cycles >= 1200)
                $fatal(1, "SUPPORT1 cycles=%0d expected<1200", cycles);
            if (stype == S_SUPPORT2 && cycles >= 800)
                $fatal(1, "SUPPORT2 cycles=%0d expected<800", cycles);
            if (stype == S_SUPPORT1 && cycles > max_support1_cycles)
                max_support1_cycles = cycles;
            if (stype == S_SUPPORT2 && cycles > max_support2_cycles)
                max_support2_cycles = cycles;

            for (int base_idx = 0; base_idx < case_weight; base_idx += 4) begin
                request_mask = '0;
                @(negedge clk);
                for (int lane = 0; lane < 4; lane++) begin
                    if (base_idx + lane < case_weight) begin
                        request_mask[lane] = 1'b1;
                        idx_raddr_flat[7*lane +: 7] = base_idx + lane;
                    end
                end
                idx_re = request_mask;
                @(posedge clk);
                #1;
                if (idx_rvalid !== request_mask)
                    $fatal(1, "Sampler read-valid mismatch case=%0d base=%0d", case_id, base_idx);
                for (int lane = 0; lane < 4; lane++) begin
                    if (request_mask[lane] && expected_idx[base_idx+lane][31:15] != 0)
                        $fatal(1, "Sampler expected index exceeds 15 bits");
                    if (request_mask[lane] && idx_rdata_flat[15*lane +: 15] !==
                        expected_idx[base_idx+lane][14:0])
                        $fatal(1,
                            "Sampler index mismatch case=%0d variant=%s index=%0d got=%0d expected=%0d",
                            case_id, variant, base_idx+lane,
                            idx_rdata_flat[15*lane +: 15], expected_idx[base_idx+lane]);
                end
            end
            @(negedge clk);
            idx_re = '0;
            @(posedge clk);
            #1;
            if (idx_rvalid != 0)
                $fatal(1, "Sampler read-valid did not clear");
        end
    endtask

    initial begin
        int manifest_fd;
        int scanned;
        int case_id;
        int case_weight;
        int stream_words;
        int stream_bytes;
        string line;
        string variant;
        string inputs;
        string expected_name;

        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        manifest_fd = $fopen("../module_vectors/sampler/manifest.txt", "r");
        if (manifest_fd == 0)
            $fatal(1, "Cannot open Sampler manifest");
        for (int header = 0; header < 3; header++)
            scanned = $fgets(line, manifest_fd);

        for (int vector_i = 0; vector_i < 300; vector_i++) begin
            scanned = $fgets(line, manifest_fd);
            if (scanned == 0)
                $fatal(1, "Missing Sampler manifest entry=%0d", vector_i);
            scanned = $sscanf(line,
                "CASE=%d VARIANT=%s WEIGHT=%d INPUTS=%s EXPECTED=%s RANDOM_STREAM_WORDS=%d RANDOM_STREAM_BYTES=%d",
                case_id, variant, case_weight, inputs, expected_name,
                stream_words, stream_bytes);
            if (scanned != 7)
                $fatal(1, "Malformed Sampler manifest entry=%0d fields=%0d", vector_i, scanned);
            run_case(case_id, variant, case_weight, stream_words, stream_bytes);
        end
        $fclose(manifest_fd);

        $display("SAMPLER MAX CYCLES: SUPPORT1=%0d SUPPORT2=%0d",
            max_support1_cycles, max_support2_cycles);
        $display("SAMPLER FAST: 300/300 PASSED");
        $finish;
    end
endmodule
