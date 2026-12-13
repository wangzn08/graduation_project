module tb_hqc_root_grid;
    localparam int CASES=4900;
    logic clk=0, rst_n=0, start=0, out_ready=0;
    always #5 clk=~clk;
    logic [127:0] anchor_values, received_symbols;
    wire ready, coefficient_read, out_valid, uncorrectable;
    wire [127:0] message;
    wire [3:0] coefficient_address;
    logic coefficient_valid;
    logic [15:0] coefficient_data;
    logic [15:0] ec[0:16*CASES-1];
    logic [127:0] h[0:CASES-1], received[0:CASES-1], expected[0:CASES-1];
    logic failed[0:CASES-1];
    int frame=0, requests=0, accepts=0;
    hqc_root_grid_ooc dut(.*);

    always @(posedge clk) begin
        coefficient_valid<=rst_n && coefficient_read;
        if (!rst_n) requests<=0;
        else if (coefficient_read) begin
            if (int'(coefficient_address)!=(requests%16)) $fatal(1,"bad coefficient address");
            coefficient_data<=ec[16*frame+int'(coefficient_address)];
            requests<=requests+1;
        end
    end

    initial begin
        $readmemh("root_grid_coefficients.mem",ec);
        $readmemh("root_grid_h.mem",h);
        $readmemh("root_grid_received.mem",received);
        $readmemh("expected_message.mem",expected);
        $readmemh("expected_status.mem",failed);
        repeat (2) @(negedge clk);
        rst_n=1;
        anchor_values=h[0];
        received_symbols=received[0];
        start=1;
        @(negedge clk);
        start=0;
        repeat (201) @(negedge clk);
        if (out_valid || ready) $fatal(1,"not busy before recovery reset");
        rst_n=0;
        @(negedge clk);
        if (!ready || out_valid || coefficient_read) $fatal(1,"reset did not cancel recovery");
        rst_n=1;
        for (frame=0; frame<CASES; frame++) begin
            if (!ready) $fatal(1,"not idle before request");
            anchor_values=h[frame];
            received_symbols=received[frame];
            start=1;
            @(negedge clk);
            start=0;
            for (int age=1; age<=226; age++) begin
                @(negedge clk);
                if (out_valid!==(age==226)) $fatal(1,"bad latency frame=%0d age=%0d",frame,age);
            end
            if (requests!=16*(frame+1) || uncorrectable!==failed[frame] ||
                message!==(failed[frame] ? 128'b0 : expected[frame]))
                $fatal(1,"output mismatch frame=%0d status=%b expected=%b got=%h expected=%h",
                       frame,uncorrectable,failed[frame],message,expected[frame]);
            if (!uncorrectable) accepts++;
            repeat (frame%4) begin
                @(negedge clk);
                if (!out_valid || uncorrectable!==failed[frame] ||
                    message!==(failed[frame] ? 128'b0 : expected[frame]))
                    $fatal(1,"incorrect output hold");
            end
            out_ready=1;
            @(negedge clk);
            out_ready=0;
        end
        if (accepts!=1700) $fatal(1,"wrong fixture acceptance count");
        $display("ROOT GRID RTL PASS cases=%0d accepted=%0d clocks=226",CASES,accepts);
        $finish;
    end
endmodule
