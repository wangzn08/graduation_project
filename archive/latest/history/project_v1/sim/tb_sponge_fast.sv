`timescale 1ns/1ps

module tb_sponge_fast import hqc_kem_pkg::*; ();
    localparam int MAX_MSG_WORDS = 555;
    localparam int MAX_OUT_WORDS = 64;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic start = 1'b0;
    hdom_e domain = H_H;
    logic [15:0] msg_len_bytes = '0;
    logic [15:0] sq_len_bytes = '0;
    logic sq_continuous = 1'b0;
    logic sq_stop = 1'b0;
    logic [63:0] msg_data = '0;
    logic [7:0] msg_keep = '0;
    logic msg_valid = 1'b0;
    logic msg_last = 1'b0;
    logic msg_ready;
    logic [63:0] sq_data;
    logic sq_valid;
    logic sq_ready = 1'b0;
    logic busy;
    logic done;

    logic [63:0] message_words [0:MAX_MSG_WORDS-1];
    logic [63:0] expected_words [0:MAX_OUT_WORDS-1];

    always #5 clk = ~clk;

    hqc_sponge_fast dut (
        .clk,
        .rst_n,
        .start,
        .domain,
        .msg_len_bytes,
        .sq_len_bytes,
        .sq_continuous,
        .sq_stop,
        .msg_data,
        .msg_keep,
        .msg_valid,
        .msg_last,
        .msg_ready,
        .sq_data,
        .sq_valid,
        .sq_ready,
        .busy,
        .done
    );

    logic [63:0] continuous_reference [0:52];

    function automatic logic [7:0] keep_for_bytes(input int byte_count);
        if (byte_count >= 8)
            keep_for_bytes = 8'hff;
        else if (byte_count == 0)
            keep_for_bytes = 8'h00;
        else
            keep_for_bytes = (9'h001 << byte_count) - 1'b1;
    endfunction

    function automatic logic [63:0] mask_for_bytes(input int byte_count);
        logic [63:0] value;
        begin
            value = '0;
            for (int byte_i = 0; byte_i < 8; byte_i++)
                if (byte_i < byte_count)
                    value[8*byte_i +: 8] = 8'hff;
            return value;
        end
    endfunction

    task automatic require_file(input string path);
        int fd;
        begin
            fd = $fopen(path, "r");
            if (fd == 0)
                $fatal(1, "Cannot open Sponge vector: %s", path);
            $fclose(fd);
        end
    endtask

    task automatic run_case(
        input int case_id,
        input hdom_e case_domain,
        input int msg_bytes,
        input int out_bytes,
        input string input_name,
        input string expected_name,
        input bit stalled
    );
        string input_path;
        string expected_path;
        int msg_words;
        int out_words;
        int sent_words;
        int received_words;
        int cycle_count;
        int timeout;
        int this_msg_bytes;
        int this_out_bytes;
        logic msg_fire;
        logic sq_fire;
        logic [63:0] sq_sample;
        logic [63:0] compare_mask;
        begin
            input_path = {"../module_vectors/sponge/", input_name};
            expected_path = {"../module_vectors/sponge/", expected_name};
            require_file(input_path);
            require_file(expected_path);
            $readmemh(input_path, message_words);
            $readmemh(expected_path, expected_words);

            msg_words = (msg_bytes + 7) / 8;
            out_words = (out_bytes + 7) / 8;
            sent_words = 0;
            received_words = 0;
            cycle_count = 0;
            timeout = 0;

            @(negedge clk);
            domain = case_domain;
            msg_len_bytes = msg_bytes[15:0];
            sq_len_bytes = out_bytes[15:0];
            sq_continuous = 1'b0;
            sq_stop = 1'b0;
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;

            while (!done && timeout < 200000) begin
                @(negedge clk);
                if (sent_words < msg_words) begin
                    this_msg_bytes = msg_bytes - 8*sent_words;
                    if (this_msg_bytes > 8) this_msg_bytes = 8;
                    msg_data = message_words[sent_words];
                    msg_keep = keep_for_bytes(this_msg_bytes);
                    msg_last = (sent_words == msg_words-1);
                    msg_valid = !stalled || ((cycle_count % 3) != 0);
                end else begin
                    msg_data = '0;
                    msg_keep = '0;
                    msg_last = 1'b0;
                    msg_valid = 1'b0;
                end
                sq_ready = !stalled || ((cycle_count % 5) != 0);

                msg_fire = msg_valid && msg_ready;
                sq_fire = sq_valid && sq_ready;
                sq_sample = sq_data;
                @(posedge clk);
                #1;

                if (msg_fire)
                    sent_words++;
                if (sq_fire) begin
                    if (received_words >= out_words)
                        $fatal(1, "Extra Sponge output case=%0d stalled=%0d", case_id, stalled);
                    this_out_bytes = out_bytes - 8*received_words;
                    if (this_out_bytes > 8) this_out_bytes = 8;
                    compare_mask = mask_for_bytes(this_out_bytes);
                    if ((sq_sample & compare_mask) !==
                        (expected_words[received_words] & compare_mask))
                        $fatal(1,
                            "Sponge mismatch case=%0d stalled=%0d word=%0d got=%016h expected=%016h",
                            case_id, stalled, received_words,
                            sq_sample, expected_words[received_words]);
                    received_words++;
                end
                cycle_count++;
                timeout++;
            end

            msg_valid = 1'b0;
            sq_ready = 1'b0;
            if (!done)
                $fatal(1, "Sponge timeout case=%0d stalled=%0d", case_id, stalled);
            if (sent_words != msg_words)
                $fatal(1, "Sponge consumed %0d/%0d words case=%0d", sent_words, msg_words, case_id);
            if (received_words != out_words)
                $fatal(1, "Sponge produced %0d/%0d words case=%0d", received_words, out_words, case_id);
            if (busy)
                $fatal(1, "Sponge busy overlaps done case=%0d", case_id);

            @(posedge clk);
            #1;
            if (done)
                $fatal(1, "Sponge done is not one cycle case=%0d", case_id);
        end
    endtask

    task automatic run_continuous_stop;
        int received_words;
        int timeout;
        logic [63:0] sample;
        begin
            // Build a control reference with the already verified finite mode.
            @(negedge clk);
            domain = X_SHAKE;
            msg_len_bytes = 16'd0;
            sq_len_bytes = 16'd424;
            sq_continuous = 1'b0;
            sq_stop = 1'b0;
            msg_valid = 1'b0;
            sq_ready = 1'b1;
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;
            received_words = 0;
            timeout = 0;
            while (!done && timeout < 20000) begin
                @(negedge clk);
                if (sq_valid && sq_ready) begin
                    continuous_reference[received_words] = sq_data;
                    received_words++;
                end
                timeout++;
            end
            if (!done || received_words != 53)
                $fatal(1, "Finite continuous-mode reference failed words=%0d", received_words);
            @(posedge clk);

            // Continuous mode must cross the former 416-byte bound, remain
            // busy, and terminate only on the explicit synchronous stop.
            @(negedge clk);
            sq_len_bytes = 16'd0;
            sq_continuous = 1'b1;
            sq_stop = 1'b0;
            sq_ready = 1'b1;
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;
            received_words = 0;
            timeout = 0;
            while (received_words < 53 && timeout < 20000) begin
                @(negedge clk);
                if (sq_valid && sq_ready) begin
                    sample = sq_data;
                    if (sample !== continuous_reference[received_words])
                        $fatal(1, "Continuous squeeze mismatch word=%0d", received_words);
                    received_words++;
                end
                if (done)
                    $fatal(1, "Continuous squeeze ended before stop word=%0d", received_words);
                timeout++;
            end
            if (received_words != 53 || !busy)
                $fatal(1, "Continuous squeeze failed to cross 416 bytes");

            @(negedge clk);
            sq_ready = 1'b0;
            sq_stop = 1'b1;
            @(posedge clk);
            #1;
            if (!done || busy)
                $fatal(1, "Continuous squeeze stop did not complete cleanly");
            @(negedge clk);
            sq_stop = 1'b0;
            sq_continuous = 1'b0;
            @(posedge clk);
            #1;
            if (done)
                $fatal(1, "Continuous squeeze done was not one cycle");
        end
    endtask

    initial begin
        int manifest_fd;
        int scanned;
        int case_id;
        int msg_bytes;
        int out_bytes;
        string line;
        string domain_name;
        string input_name;
        string expected_name;
        string random_words;
        hdom_e case_domain;

        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        run_continuous_stop();

        manifest_fd = $fopen("../module_vectors/sponge/manifest.txt", "r");
        if (manifest_fd == 0)
            $fatal(1, "Cannot open Sponge manifest");
        for (int header = 0; header < 3; header++)
            scanned = $fgets(line, manifest_fd);

        for (int vector_i = 0; vector_i < 100; vector_i++) begin
            scanned = $fscanf(manifest_fd,
                "CASE=%d DOMAIN=%s MSG_BYTES=%d OUTPUT_BYTES=%d INPUT=%s EXPECTED=%s RANDOM_STREAM_WORDS=%s\n",
                case_id, domain_name, msg_bytes, out_bytes,
                input_name, expected_name, random_words);
            if (scanned != 7)
                $fatal(1, "Malformed Sponge manifest entry=%0d fields=%0d", vector_i, scanned);
            if (domain_name == "SHA3-256")
                case_domain = H_H;
            else if (domain_name == "SHA3-512")
                case_domain = H_I;
            else if (domain_name == "SHAKE256")
                case_domain = X_SHAKE;
            else
                $fatal(1, "Unknown Sponge domain: %s", domain_name);

            run_case(case_id, case_domain, msg_bytes, out_bytes,
                input_name, expected_name, 1'b0);
            run_case(case_id, case_domain, msg_bytes, out_bytes,
                input_name, expected_name, 1'b1);
        end
        $fclose(manifest_fd);

        $display("SPONGE FAST: 200/200 PASSED + CONTINUOUS STOP");
        $finish;
    end
endmodule
