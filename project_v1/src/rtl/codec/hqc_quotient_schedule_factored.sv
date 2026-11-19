// Quotient schedule: F depends on power/group, E on degree/group.
// Register both lookup results before assembling the schedule word.
module hqc_quotient_schedule_factored (
    input wire clk,
    input wire [9:0] address,
    output wire [31:0] word_out
);
    (* rom_style = "distributed" *) logic [13:0] f_rom[0:63];
    (* rom_style = "distributed" *) logic [11:0] e_rom[0:63];
    logic [13:0] f_q;
    logic [11:0] e_q;
    logic [1:0] rotation_q;
    wire [3:0] paired;

    initial for (int entry=0; entry<64; entry++) begin
        int variable_field, group_id, base;
        logic [3:0] f_valid, e_valid;
        logic [7:0] f_rows, e_rows;
        variable_field=entry/4;
        group_id=entry%4;
        base=variable_field+1+4*group_id;
        f_valid='0; e_valid='0;
        f_rows='0; e_rows='0;
        for (int bank=0; bank<4; bank++) begin
            int f_row, e_top;
            f_row=base/4+(bank<base%4 ? 1 : 0);
            e_top=variable_field>bank ? (variable_field-1-bank)/4 : 0;
            if (f_row<4) begin
                f_valid[bank]=1'b1;
                f_rows[2*bank+:2]=2'(f_row);
            end
            if (variable_field>bank && e_top>=group_id) begin
                e_valid[bank]=1'b1;
                e_rows[2*bank+:2]=2'(e_top-group_id);
            end
        end
        f_rom[entry]={f_valid,f_rows,1'(base>=12),1'(group_id==0)};
        e_rom[entry]={e_valid,e_rows};
    end

    always_ff @(posedge clk) begin
        f_q<=f_rom[address[5:0]];
        e_q<=e_rom[{address[9:6],address[1:0]}];
        rotation_q<=address[7:6]+address[3:2];
    end
    for (genvar bank=0; bank<4; bank++) begin : g_pair
        wire [1:0] e_bank=rotation_q-2'(bank);
        assign paired[bank]=f_q[10+bank] && e_q[8+e_bank];
    end
    assign word_out={f_q[13:2],e_q,paired,f_q[1:0],rotation_q};
endmodule
