`timescale 1ns/1ps
module tb_hqc51_decode;
    logic clk=0, rst_n=0, start=0, in_valid=0, in_last=0, out_ready=0;
    always #4 clk=~clk;
    logic [127:0] in_word;
    wire [127:0] out_word;
    wire [15:0] out_keep;
    wire in_ready,out_valid,out_last,uncorrectable,busy,done;
    hqc_codec_aligned #(
        .HQC51(1),.DECODE_ONLY(1),
        .MATRIX_FILE("../reports/wb_anchor_vectors/anchor_matrix.mem"),
        .METADATA_FILE("../reports/wb_anchor_vectors/point_metadata.mem"),
        .POLYNOMIAL_FILE("../reports/wb_anchor_vectors/anchor_polynomial.mem"),
        .OUTPUT_METADATA_FILE("../reports/wb_anchor_vectors/output_metadata.mem")
    ) dut(.clk,.rst_n,.start,.decode(1'b1),.in_word,.in_keep(16'hffff),.in_valid,.in_last,
          .in_ready,.out_word,.out_keep,.out_valid,.out_last,.out_ready,.uncorrectable,.busy,.done);

    logic [7:0] residual[2208], rm_symbols[46], m[16];
    string vectors, base, prefix;
    int count, cycle=0, seen, first, last, front_done, max_first=0, max_last=0;
    int last_retire, last_pop;
    int max_to_retire=0, max_to_pop=0, max_after_pop=0;
    int max_front_tail=0, max_recover=0;
    int mutated_bad=0, beyond_bad=0;
    always @(posedge clk) begin
        cycle++;
        if (start) begin
            seen=0; first=-1; last=-1; front_done=-1;
            last_retire=-1; last_pop=-1;
        end
        if (rst_n && dut.u_rs.front_done) front_done=cycle;
        if (rst_n && dut.retire && dut.retired_q==45) last_retire=cycle;
        if (rst_n && dut.u_rs.u_front.pop && dut.u_rs.u_front.consumed_q==45) last_pop=cycle;
        if (rst_n && in_valid && in_ready) begin
            if (first<0) first=cycle;
            if (in_last) last=cycle;
        end
        if (rst_n && dut.rm_done) begin
            if (seen>=46 || dut.rm_symbol !== rm_symbols[seen])
                $fatal(1,"RM mismatch %s symbol=%0d actual=%h expected=%h",base,seen,dut.rm_symbol,rm_symbols[seen]);
            seen++;
        end
    end

    initial begin
        if (!$value$plusargs("vectors=%s",vectors)) $fatal(1,"Missing vectors");
        if (!$value$plusargs("cases=%d",count)) count=100;
        if (count<1 || count>100) $fatal(1,"Invalid test count");
        repeat(16) @(negedge clk); // Wait through the UNISIM startup reset.
        rst_n=1;
        for(int i=0;i<count;i++) for(int kind=0;kind<4;kind++) begin
            int to_first, to_last;
            base=$sformatf("%s/case_%0d%0d%0d",vectors,i/100,i/10%10,i%10);
            case (kind)
                0: prefix={base,"_"};
                1: prefix={base,"_reject_"};
                2: prefix={base,"_rs15_"};
                3: prefix={base,"_rs16_"};
            endcase
            foreach (residual[j]) residual[j]='x;
            foreach (rm_symbols[j]) rm_symbols[j]='x;
            foreach (m[j]) m[j]='x;
            $readmemh({prefix,"residual.mem"},residual);
            $readmemh({prefix,"rm_symbols.mem"},rm_symbols);
            $readmemh({base,"_m.mem"},m);
            foreach (residual[j]) if ($isunknown(residual[j])) $fatal(1,"Missing residual byte");
            foreach (rm_symbols[j]) if ($isunknown(rm_symbols[j])) $fatal(1,"Missing RM symbol");
            foreach (m[j]) if ($isunknown(m[j])) $fatal(1,"Missing message byte");
            start=1;
            @(negedge clk);
            start=0;
            if (!busy) $fatal(1,"Decoder start not accepted");
            for(int w=0;w<138;w++) begin
                for(int j=0;j<16;j++) in_word[8*j +:8]=residual[16*w+j];
                in_last=w==137;
                in_valid=1;
                do @(posedge clk); while (!in_ready);
                @(negedge clk);
            end
            in_valid=0; in_last=0;
            while (!out_valid) @(negedge clk);
            to_first=cycle-first; to_last=cycle-last;
            if (seen!=46 || last<0 || last_retire<last || last_pop<last_retire ||
                front_done<last_pop || !out_last || out_keep!==16'hffff || $isunknown(out_word))
                $fatal(1,"Invalid decoder result %s",prefix);
            if (kind==0 || kind==2) begin
                if (uncorrectable !== 1'b0) $fatal(1,"Correctable residual flagged uncorrectable %s",prefix);
                foreach (m[j]) if (out_word[8*j +:8] !== m[j]) $fatal(1,"Message mismatch %s byte=%0d",prefix,j);
            end else begin
                if ($isunknown(uncorrectable)) $fatal(1,"Unknown decoder status %s",prefix);
                if (uncorrectable && kind==1) mutated_bad++;
                if (uncorrectable && kind==3) beyond_bad++;
            end
            if (to_first>max_first) max_first=to_first;
            if (to_last>max_last) max_last=to_last;
            if (last_retire-last>max_to_retire) max_to_retire=last_retire-last;
            if (last_pop-last_retire>max_to_pop) max_to_pop=last_pop-last_retire;
            if (front_done-last_pop>max_after_pop) max_after_pop=front_done-last_pop;
            if (front_done-last>max_front_tail) max_front_tail=front_done-last;
            if (cycle-front_done>max_recover) max_recover=cycle-front_done;
            out_ready=1;
            @(negedge clk);
            out_ready=0;
            if (!done) $fatal(1,"Missing decoder done %s",prefix);
            @(negedge clk);
        end
        $display("HQC51 DECODE PASS: cases=%0d per class first/last=%0d/%0d cycles mutated_uncorrectable=%0d rs16_uncorrectable=%0d",
            count,max_first,max_last,mutated_bad,beyond_bad);
        $display("Decoder tail breakdown: last to front done=%0d, front done to message=%0d (maxima)",
            max_front_tail,max_recover);
        $display("Decoder front breakdown: last word to last retire=%0d, last retire to last pop=%0d, last pop to front done=%0d (maxima)",
            max_to_retire,max_to_pop,max_after_pop);
        $finish;
    end
    initial begin #10000000; $fatal(1,"Decode timeout"); end
endmodule
