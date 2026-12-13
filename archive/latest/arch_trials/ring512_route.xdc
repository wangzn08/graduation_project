create_clock -name clk -period 8.000 [get_ports clk]
create_clock -name clk_fast -period 4.000 -waveform {2.000 4.000} [get_ports clk_fast]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y1 [get_ports clk_fast]
