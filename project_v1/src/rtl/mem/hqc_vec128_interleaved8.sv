module hqc_vec128_interleaved8 (
    input  logic clk,
    input  logic rst,
    input  hqc_kem_pkg::vec_slot_e scalar_slot,
    input  logic [7:0] scalar_addr,
    input  logic scalar_we,
    input  logic scalar_re,
    input  logic [127:0] scalar_wdata,
    output logic [127:0] scalar_rdata,
    output logic scalar_rvalid,
    input  hqc_kem_pkg::vec_slot_e aux_slot,
    input  logic [7:0] aux_addr,
    input  logic aux_re,
    output logic [127:0] aux_rdata,
    output logic aux_rvalid,
    input  hqc_kem_pkg::vec_slot_e mul_slot,
    input  logic [7:0] mul_re,
    input  wire [5:0] mul_row [0:7],
    output wire [127:0] mul_rdata [0:7],
    output logic [7:0] mul_rvalid
);
    import hqc_kem_pkg::*;

    localparam int BANKS = 8;
    localparam int SLOT_ROWS = 18;
    localparam int PHYS_ROWS = 7*SLOT_ROWS;

    logic [2:0] scalar_bank;
    logic [2:0] aux_bank;
    logic [6:0] scalar_phys_row;
    logic [6:0] aux_phys_row;
    logic [6:0] mul_phys_row [0:BANKS-1];
    logic [127:0] scalar_masked_wdata;
    logic [2:0] scalar_bank_q;
    logic [2:0] aux_bank_q;
    logic scalar_rvalid_q;
    logic aux_rvalid_q;
    wire [127:0] scalar_bank_rdata [0:BANKS-1];
    wire [127:0] port_b_rdata [0:BANKS-1];
    logic [BANKS-1:0] port_b_re;
    logic [6:0] port_b_row [0:BANKS-1];
    logic mul_active;

    function automatic logic [6:0] slot_base(input vec_slot_e slot);
        case (slot)
            SLOT0: slot_base = 7'd0;
            SLOT1: slot_base = 7'd18;
            SLOT2: slot_base = 7'd36;
            SLOT3: slot_base = 7'd54;
            SLOT4: slot_base = 7'd72;
            SLOT5: slot_base = 7'd90;
            default: slot_base = 7'd108;
        endcase
    endfunction

    assign scalar_bank = scalar_addr[2:0];
    assign aux_bank = aux_addr[2:0];
    assign scalar_phys_row = slot_base(scalar_slot) +
                             {2'b00, scalar_addr[7:3]};
    assign aux_phys_row = slot_base(aux_slot) +
                          {2'b00, aux_addr[7:3]};
    assign mul_active = |mul_re;

    always_comb begin
        scalar_masked_wdata = scalar_wdata;
        if ((scalar_addr == 8'd138) && (scalar_slot != SLOT2))
            scalar_masked_wdata[127:5] = '0;

        for (int bank = 0; bank < BANKS; bank++) begin
            mul_phys_row[bank] = slot_base(mul_slot) + mul_row[bank];
            if (mul_active) begin
                port_b_re[bank] = mul_re[bank];
                port_b_row[bank] = mul_phys_row[bank];
            end else begin
                port_b_re[bank] = aux_re && (aux_bank == bank[2:0]);
                port_b_row[bank] = aux_phys_row;
            end
        end
    end

    generate
        for (genvar bank = 0; bank < BANKS; bank++) begin : g_bank
            logic [127:0] scalar_rdata_q;
            logic [127:0] port_b_rdata_q;

            assign scalar_bank_rdata[bank] = scalar_rdata_q;
            assign port_b_rdata[bank] = port_b_rdata_q;
            assign mul_rdata[bank] = port_b_rdata[bank];

`ifdef HQC_VIVADO
            xpm_memory_tdpram #(
                .ADDR_WIDTH_A(7), .ADDR_WIDTH_B(7), .AUTO_SLEEP_TIME(0),
                .BYTE_WRITE_WIDTH_A(128), .BYTE_WRITE_WIDTH_B(128),
                .CLOCKING_MODE("common_clock"), .ECC_MODE("no_ecc"),
                .MEMORY_INIT_FILE("none"), .MEMORY_INIT_PARAM("0"),
                .MEMORY_OPTIMIZATION("true"), .MEMORY_PRIMITIVE("block"),
                .MEMORY_SIZE(PHYS_ROWS*128),
                .MESSAGE_CONTROL(0),
                .READ_DATA_WIDTH_A(128), .READ_DATA_WIDTH_B(128),
                .READ_LATENCY_A(1), .READ_LATENCY_B(1),
                .READ_RESET_VALUE_A("0"), .READ_RESET_VALUE_B("0"),
                .RST_MODE_A("SYNC"), .RST_MODE_B("SYNC"),
                .SIM_ASSERT_CHK(0), .USE_EMBEDDED_CONSTRAINT(0),
                .USE_MEM_INIT(0), .WAKEUP_TIME("disable_sleep"),
                .WRITE_DATA_WIDTH_A(128), .WRITE_DATA_WIDTH_B(128),
                .WRITE_MODE_A("read_first"), .WRITE_MODE_B("read_first")
            ) u_mem (
                .clka(clk),
                .ena((scalar_we || scalar_re) &&
                     (scalar_bank == bank[2:0])),
                .wea(scalar_we && (scalar_bank == bank[2:0])),
                .addra(scalar_phys_row), .dina(scalar_masked_wdata),
                .injectsbiterra(1'b0), .injectdbiterra(1'b0),
                .regcea(1'b1), .rsta(1'b0), .douta(scalar_rdata_q),
                .sbiterra(), .dbiterra(),
                .clkb(clk), .enb(port_b_re[bank]), .web(1'b0),
                .addrb(port_b_row[bank]), .dinb('0),
                .injectsbiterrb(1'b0), .injectdbiterrb(1'b0),
                .regceb(1'b1), .rstb(1'b0), .doutb(port_b_rdata_q),
                .sbiterrb(), .dbiterrb(), .sleep(1'b0)
            );
`else
            for (genvar slice = 0; slice < 4; slice++) begin : g_slice
                (* ram_style = "block" *)
                logic [31:0] mem [0:PHYS_ROWS-1];

                always_ff @(posedge clk) begin
                    if (scalar_we && (scalar_bank == bank[2:0]))
                        mem[scalar_phys_row] <=
                            scalar_masked_wdata[slice*32 +: 32];
                    if (scalar_re && (scalar_bank == bank[2:0]))
                        scalar_rdata_q[slice*32 +: 32] <=
                            mem[scalar_phys_row];
                    if (port_b_re[bank])
                        port_b_rdata_q[slice*32 +: 32] <=
                            mem[port_b_row[bank]];
                end
            end
`endif
        end
    endgenerate

    always_ff @(posedge clk) begin
        if (rst) begin
            scalar_bank_q <= '0;
            aux_bank_q <= '0;
            scalar_rvalid_q <= 1'b0;
            aux_rvalid_q <= 1'b0;
            mul_rvalid <= '0;
        end else begin
            scalar_bank_q <= scalar_bank;
            aux_bank_q <= aux_bank;
            scalar_rvalid_q <= scalar_re;
            aux_rvalid_q <= aux_re && !mul_active;
            mul_rvalid <= mul_re;
        end
    end

    always_comb begin
        scalar_rdata = scalar_bank_rdata[scalar_bank_q];
        scalar_rvalid = scalar_rvalid_q;
        aux_rdata = port_b_rdata[aux_bank_q];
        aux_rvalid = aux_rvalid_q;
    end

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (!rst) begin
            assert (!(mul_active && aux_re))
                else $fatal(1, "canonical vector Port B owner collision");
            if (scalar_we || scalar_re)
                assert (scalar_addr < 139)
                    else $fatal(1, "canonical scalar address out of range");
            if (aux_re)
                assert (aux_addr < 139)
                    else $fatal(1, "canonical auxiliary address out of range");
            for (int bank = 0; bank < BANKS; bank++)
                if (mul_re[bank])
                    assert (mul_row[bank] < SLOT_ROWS)
                        else $fatal(1,
                                    "canonical multiplier row out of range");
        end
    end
`endif
endmodule
