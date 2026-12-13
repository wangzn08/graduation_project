create_clock -period 8.000 -name clk [get_ports clk]
create_generated_clock -name clk_fast -source [get_ports clk] -edges {1 2 3} -edge_shift {2.000 0.000 -2.000} [get_ports clk_fast]
