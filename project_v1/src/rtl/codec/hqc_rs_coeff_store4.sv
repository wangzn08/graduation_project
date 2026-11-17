// Four low-bit-interleaved TDP banks. Each word packs {E,Q}; row occupies
// address bit 3. During recovery the losing Q row becomes the F workspace.
module hqc_rs_coeff_store4(
    input wire clk,rst_n,recovery,
    input wire [1:0] basis_re,basis_we,
    input wire [4:0] basis_ra[0:1],
    input wire [4:0] basis_wa,
    input wire [15:0] basis_wd[0:1],
    output wire [15:0] basis_rd[0:1],
    input wire [3:0] recover_re[0:1],
    input wire [3:0] recover_ra[0:1][0:3],
    input wire [3:0] recover_we,
    input wire [3:0] recover_wa[0:3],
    input wire [7:0] recover_wd,
    output wire [15:0] recover_rd[0:1][0:3]
);
    logic [1:0] bank_tag_q[0:1];
    wire [15:0] data[0:1][0:3];
    for(genvar port_id=0;port_id<2;port_id++) begin : g_tag
        always_ff @(posedge clk) if(basis_re[port_id]) bank_tag_q[port_id]<=basis_ra[port_id][1:0];
        assign basis_rd[port_id]=data[port_id][bank_tag_q[port_id]];
    end
    for(genvar bank=0;bank<4;bank++) begin : g_bank
        (* ram_style="block" *) logic [15:0] memory[0:15];
        for(genvar port_id=0;port_id<2;port_id++) begin : g_port
            logic [15:0] read_q;
            wire we=recovery ? (port_id==0 && recover_we[bank]):
                (basis_we[port_id] && basis_wa[1:0]==2'(bank));
            wire re=recovery ? recover_re[port_id][bank]:
                (basis_re[port_id] && basis_ra[port_id][1:0]==2'(bank));
            wire [3:0] address=recovery ?
                (we ? recover_wa[bank]:recover_ra[port_id][bank]):
                {1'(port_id),we ? basis_wa[4:2]:basis_ra[port_id][4:2]};
            wire [15:0] wd=recovery ? {8'd0,recover_wd}:basis_wd[port_id];
            always_ff @(posedge clk) begin
                if(we) memory[address]<=wd;
                if(re) read_q<=memory[address];
            end
            assign data[port_id][bank]=read_q;
            assign recover_rd[port_id][bank]=read_q;
`ifndef SYNTHESIS
            always @(posedge clk) if(rst_n) begin
                if(!recovery && we && re)
                    assert(basis_wa==basis_ra[port_id]) else $fatal(1,"Basis TDP port oversubscribed");
                if(recovery && we && re)
                    assert(recover_wa[bank]==recover_ra[port_id][bank]) else $fatal(1,"Recovery prefetch/write address mismatch");
            end
`endif
        end
    end
endmodule
