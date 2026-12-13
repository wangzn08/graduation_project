`timescale 1ns/1ps
module tb_rs_aligned #(parameter bit PIPELINED_DIVISION=1,
                      parameter int FRAME_COUNT=128,parameter bit FIXED_GAP_ALL=0);
    localparam DIR="../../reports/wb_anchor_vectors";
    logic clk=0,rst_n=0,start=0,in_valid=0,out_ready=0;
    logic [7:0] in_symbol;
    wire in_ready,busy,out_valid,uncorrectable,done;
    wire [127:0] message;
    logic [7:0] inputs[0:FRAME_COUNT*46-1];
    logic [127:0] expected[0:FRAME_COUNT-1];
    logic expected_status[0:FRAME_COUNT-1];
    longint cycles=0;
    int fixed_tail=-1,max_tail=0;
`ifdef HQC_DIRECT_RECOVERY
    logic [7:0] expected_direct_n[0:FRAME_COUNT*31-1],expected_direct_f[0:FRAME_COUNT*16-1];
    logic [7:0] expected_direct_r[0:FRAME_COUNT*15-1];
    logic [15:0] direct_degree_seen=0;
    int direct_frame=-1;
    int direct_n_checks=0,direct_f_checks=0,direct_r_checks=0;
    always @(posedge clk) if(rst_n && direct_frame>=0 && dut.recover_phase_q && dut.u_recover.state==dut.u_recover.Q_FACTOR) begin
        if(dut.products[7:0]!==expected_direct_f[direct_frame*16+int'(dut.u_recover.power_q)])
            $fatal(1,"direct quotient frame=%0d p=%0d got=%02h want=%02h",direct_frame,dut.u_recover.power_q,
                dut.products[7:0],expected_direct_f[direct_frame*16+int'(dut.u_recover.power_q)]);
        direct_f_checks++;
        if(dut.u_recover.power_q==15) direct_degree_seen[dut.u_recover.degree_q]=1;
        if(dut.u_recover.power_q==14) for(int k=0;k<31;k++) begin
            if(dut.u_recover.numerator[k]!==expected_direct_n[direct_frame*31+k])
                $fatal(1,"direct numerator frame=%0d k=%0d",direct_frame,k);
            direct_n_checks++;
        end
    end
    always @(posedge clk) if(rst_n && direct_frame>=0 && dut.recover_phase_q &&
        dut.u_recover.state==dut.u_recover.R_MAC && dut.u_recover.rem_pending_q && dut.u_recover.rem_tag_q[0]) begin
        if(dut.u_recover.rem_value!==expected_direct_r[direct_frame*15+int'(dut.u_recover.rem_tag_q[14:10])])
            $fatal(1,"direct remainder frame=%0d k=%0d",direct_frame,dut.u_recover.rem_tag_q[14:10]);
        direct_r_checks++;
    end
`endif
    always #5 clk=~clk;
    always @(posedge clk) cycles<=cycles+1;
`ifndef HQC_GAO_CONTROL
`ifndef HQC_DIRECT_RECOVERY
    always @(posedge clk) if(rst_n && PIPELINED_DIVISION && dut.u_recover.state==dut.u_recover.PIPE_RUN)
        if($isunknown(dut.products))
            $fatal(1,"division X de=%0d p=%0d g=%0d factor=%h next=%h ram=%h/%h/%h/%h",
                dut.u_recover.degree_q,dut.u_recover.power_q,dut.u_recover.group_q,
                dut.u_recover.factor_q,dut.u_recover.next_lead_q,
                dut.u_recover.ram_data[0],dut.u_recover.ram_data[1],dut.u_recover.ram_data[2],dut.u_recover.ram_data[3]);
`endif
    hqc_rs_aligned #(.MATRIX_FILE({DIR,"/anchor_matrix.mem"}),.METADATA_FILE({DIR,"/point_metadata.mem"}),
        .POLYNOMIAL_FILE({DIR,"/anchor_polynomial.mem"}),.OUTPUT_METADATA_FILE({DIR,"/output_metadata.mem"}),
        .PIPELINED_DIVISION(PIPELINED_DIVISION)
`ifdef HQC_DECODE_PREFIX_OVERLAY_TEST
        ,.SHARE_PREFIX_ROM(1)
`endif
    ) dut(
`ifdef HQC_DECODE_PREFIX_OVERLAY_TEST
        .shared_prefix_address(32'd0),.shared_prefix_enable(1'b0),.shared_prefix_real(1'b0),
        .shared_prefix_coefficient(),
`endif
        .*);
`else
    hqc_rs_gao #(.MATRIX_FILE({DIR,"/gao_matrix.mem"}),.MODULUS_FILE({DIR,"/gao_modulus.mem"}),
        .OUTPUT_METADATA_FILE({DIR,"/output_metadata.mem"})) dut(.*);
`endif
    task automatic begin_frame;
        begin
            while(busy) @(negedge clk);
            @(negedge clk); start=1;
            @(negedge clk); start=0;
        end
    endtask
    task automatic send(input logic [7:0] value,output longint accepted);
        begin
            @(negedge clk); in_symbol=value; in_valid=1;
            while(!in_ready) @(negedge clk);
            @(posedge clk); accepted=cycles;
            @(negedge clk); in_valid=0;
        end
    endtask
    task automatic reset_abort(input bit in_recovery,input int recovery_wait=70);
        longint unused;
        begin
            begin_frame();
            for(int j=0;j<(in_recovery ? 46 : 1);j++) send(inputs[j],unused);
            if(in_recovery) begin
`ifdef HQC_GAO_CONTROL
                while(dut.state!=dut.WAIT_RECOVERY) @(negedge clk);
`else
                while(!dut.recover_phase_q) @(negedge clk);
`endif
                repeat(recovery_wait) @(negedge clk);
            end else repeat(5) @(negedge clk);
            rst_n=0; in_valid=0; out_ready=0;
            repeat(3) @(negedge clk); rst_n=1;
            repeat(2) @(negedge clk);
            if(busy || out_valid) $fatal(1,"RS online reset failed");
        end
    endtask
    initial begin
        $readmemh({DIR,"/input_symbols.mem"},inputs);
        $readmemh({DIR,"/expected_message.mem"},expected);
        $readmemh({DIR,"/expected_status.mem"},expected_status);
`ifdef HQC_DIRECT_RECOVERY
        $readmemh({DIR,"/expected_direct_n.mem"},expected_direct_n);
        $readmemh({DIR,"/expected_direct_f.mem"},expected_direct_f);
        $readmemh({DIR,"/expected_direct_r.mem"},expected_direct_r);
`endif
        repeat(4) @(negedge clk); rst_n=1;
        reset_abort(0); reset_abort(1);
`ifdef HQC_DIRECT_RECOVERY
        reset_abort(1,135); reset_abort(1,170); reset_abort(1,230);
`endif
        for(int frame=0;frame<FRAME_COUNT;frame++) begin
            longint last_input;
`ifdef HQC_DIRECT_RECOVERY
            direct_frame=frame;
`endif
            begin_frame();
            for(int j=0;j<46;j++) begin
                send(inputs[46*frame+j],last_input);
                if((FIXED_GAP_ALL || frame<64) && j<45) repeat(14) @(negedge clk);
                else if(!FIXED_GAP_ALL && frame>=96) repeat($urandom_range(0,20)) @(negedge clk);
            end
            while(!out_valid && cycles-last_input<4000) @(negedge clk);
            if(!out_valid) $fatal(1,"RS online timeout frame=%0d",frame);
            if(message!==expected[frame] || uncorrectable!==expected_status[frame])
                $fatal(1,"RS online mismatch frame=%0d got=%032h bad=%0d expected=%032h bad=%0d",
                       frame,message,uncorrectable,expected[frame],expected_status[frame]);
            if(FIXED_GAP_ALL || frame<64) begin
                if(fixed_tail<0) fixed_tail=int'(cycles-last_input);
                if(cycles-last_input!=fixed_tail) $fatal(1,"RS online variable completion");
            end
            if(cycles-last_input>max_tail) max_tail=int'(cycles-last_input);
            repeat(7) begin
                @(negedge clk);
                if(!out_valid || message!==expected[frame] || uncorrectable!==expected_status[frame])
                    $fatal(1,"RS online output changed under stall");
            end
            out_ready=1;
            @(negedge clk); out_ready=0;
            if(!done || busy) $fatal(1,"RS online output completion");
        end
`ifdef HQC_DIRECT_RECOVERY
        if(direct_n_checks!=FRAME_COUNT*31 || direct_f_checks!=FRAME_COUNT*16 || direct_r_checks!=FRAME_COUNT*15) $fatal(1,"direct intermediate coverage incomplete");
        if(FRAME_COUNT==4900 && direct_degree_seen!=16'hffff) $fatal(1,"direct degree coverage incomplete");
        $display("RS DIRECT INTERMEDIATES: N=%0d F=%0d R=%0d PASSED",direct_n_checks,direct_f_checks,direct_r_checks);
        $display("RS DIRECT DEGREE COVERAGE: %04h",direct_degree_seen);
`endif
`ifdef HQC_GAO_CONTROL
        $display("RS GAO: %0d bounded C/Gao-checked frames PASSED",FRAME_COUNT);
        $display("RS GAO: GAP16_TAIL=%0d MAX_STIMULUS_TAIL=%0d",fixed_tail,max_tail);
`else
        $display("RS ONLINE: %0d bounded C/Gao-checked frames PASSED",FRAME_COUNT);
        $display("RS ONLINE: GAP16_TAIL=%0d MAX_STIMULUS_TAIL=%0d",fixed_tail,max_tail);
`endif
        $finish;
    end
    initial begin #200000000; $fatal(1,"RS online global timeout"); end
endmodule
