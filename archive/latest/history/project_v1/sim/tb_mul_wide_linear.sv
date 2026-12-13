`timescale 1ns/1ps
module tb_mul_wide_linear #(
    parameter bit FAST_CAPTURE = 0,
    parameter bit PACKED_ROWS = 0,
    parameter int LANES = 8
);
    bit clk = 0, clk_fast = 0, rst_n = 0, start = 0, idx_we = 0, load_we = 0;
    logic [6:0] weight, idx_addr;
    logic [14:0] idx_data;
    logic [7:0] load_addr;
    logic [6:0] load_slot_base = 0, source_slot_base = 0;
    logic [127:0] load_data;
    wire result_we, busy, done;
    wire [7:0] result_addr;
    wire [127:0] result_data;
    logic [127:0] dense [0:138], result [0:138];
    int indices [0:74];
    int received, fd, max75 = 0, max66 = 0;
    hqc_wide_linear_timing_top #(.FAST_CAPTURE(FAST_CAPTURE),.PACKED_ROWS(PACKED_ROWS),.LANES(LANES)) dut (.*);
    initial begin
        #8 clk = 1;
        forever #4 clk = ~clk;
    end
    always #2 clk_fast = ~clk_fast;
    always @(posedge clk) if (result_we) begin
        if (result_addr !== 8'(received) || $isunknown(result_data))
            $fatal(1,"wide result stream invalid word=%0d received=%0d",result_addr,received);
        result[received] = result_data;
        received++;
    end
    task automatic pulse;
        @(negedge clk); start = 1;
        @(negedge clk); start = 0;
    endtask
    function automatic logic [127:0] shadow_word(input int p);
        return p == 138 ? 128'd19 : (128'hcafe0123_456789ab_abcd4567_89abc0de ^ 128'(p));
    endfunction
    task automatic check_shadow_slot;
        source_slot_base = load_slot_base;
        weight = 1;
        idx_we = 1;
        idx_addr = 0;
        idx_data = 0;
        @(negedge clk); idx_we = 0;
        received = 0;
        pulse();
        repeat (250) begin
            if (done) break;
            @(negedge clk);
        end
        if (!done || received != 139) $fatal(1,"wide shadow slot timeout");
        for (int p=0; p<139; p++)
            if (result[p] !== shadow_word(p))
                $fatal(1,"wide shadow slot concurrent write lost at word %0d",p);
        $display("WIDE concurrent shadow writes: 139/139 PASSED");
        @(negedge clk);
    endtask
    task automatic run_case(input int id, w);
        bit [17668:0] used;
        int cycles, candidate;
        weight = 7'(w);
        source_slot_base = PACKED_ROWS ? 7'(18*(id % 7)) : '0;
        load_slot_base = source_slot_base;
        for (int p=0; p<139; p++) begin
            @(negedge clk);
            dense[p] = id == 0 ? '1 : {$urandom,$urandom,$urandom,$urandom};
            if (p == 138) dense[p][127:5] = '0;
            load_we = 1;
            load_addr = 8'(p);
            load_data = dense[p];
        end
        @(negedge clk); load_we = 0;
        used = '0;
        for (int k=0; k<w; k++) begin
            @(negedge clk);
            if (id == 168) candidate = (k % 2) * 17408 + k;
            else if (id >= 40) candidate = ((id % 2) ? 137*128 : 0) + id - 40;
            else if (id <= 6) begin
                case (id)
                    0: candidate = 0;
                    1: candidate = 127;
                    2: candidate = 128;
                    3: candidate = 17668;
                    4: candidate = (k % 2) * 17408 + k;
                    5: candidate = 17668 - k;
                    default: candidate = 7 + 128*k;
                endcase
            end else begin
                do candidate = $urandom_range(17668,0); while (used[candidate]);
            end
            used[candidate] = 1;
            indices[k] = candidate;
            idx_we = 1;
            idx_addr = 7'(k);
            idx_data = 15'(candidate);
        end
        @(negedge clk); idx_we = 0;
        if (id == 4) begin
            received = 0;
            pulse();
            repeat (101) @(posedge clk);
            #1 rst_n = 0;
            repeat (4) @(posedge clk);
            #1 rst_n = 1;
        end
        received = 0;
        pulse();
        if (PACKED_ROWS) begin
            load_slot_base = source_slot_base == 108 ? 0 : source_slot_base + 7'd18;
            load_addr = 8'(id % 139);
            load_data = {$urandom,$urandom,$urandom,$urandom};
            load_we = id != 4;
        end
        cycles = 0;
        while (!done && cycles < 2000) begin
            @(negedge clk); cycles++;
            if (PACKED_ROWS && id == 4) begin
                load_we = cycles >= 64 && cycles < 203;
                if (load_we) begin
                    load_addr = 8'(cycles - 64);
                    load_data = shadow_word(cycles - 64);
                end
            end
        end
        if (!done || received != 139) $fatal(1,"wide result timeout");
        load_we = 0;
        if (w == 75 && cycles > max75) max75 = cycles;
        if (w == 66 && cycles > max66) max66 = cycles;
        $display("WIDE PASS case=%0d weight=%0d cycles=%0d",id,w,cycles);
        $fwrite(fd,"%0d\n",w);
        for (int k=0; k<w; k++) $fwrite(fd,"%04x ",indices[k]);
        for (int k=0; k<277; k++)
            if (k%2 == 0) $fwrite(fd,"%016x ",dense[k/2][63:0]);
            else $fwrite(fd,"%016x ",dense[k/2][127:64]);
        for (int k=0; k<277; k++)
            if (k%2 == 0) $fwrite(fd,"%016x ",result[k/2][63:0]);
            else $fwrite(fd,"%016x ",result[k/2][127:64]);
        $fwrite(fd,"\n");
        @(negedge clk);
    endtask
    initial begin
        fd = $fopen("wide_cases.txt","w");
        if (!fd) $fatal(1,"cannot open C comparison file");
        repeat (4) @(posedge clk);
        #1 rst_n = 1;
        for (int i=0; i<40; i++) begin
            run_case(i, i<4 ? 1 : i%2 ? 66 : 75);
            if (PACKED_ROWS && i == 4) check_shadow_slot();
        end
        for (int i=40; i<168; i++) run_case(i,1);
        $display("WIDE before weight-66 stress max66=%0d",max66);
        run_case(168,66);
        $fclose(fd);
        if (LANES == 8 && (max66 != 1434 || max75 != 1604)) $fatal(1,"wide cycle bound violated");
        if (LANES == 16 && (max66 > 900 || max75 > 900)) $fatal(1,"wide16 performance target missed");
        $display("WIDE 169/169 PASSED max66=%0d max75=%0d",max66,max75);
        $finish;
    end
endmodule
