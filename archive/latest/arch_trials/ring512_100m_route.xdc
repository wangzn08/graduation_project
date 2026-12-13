create_clock -name clk -period 10.0000 [get_ports clk]
create_clock -name clk_fast -period 5.0000 -waveform {2.5000 5.0000} [get_ports clk_fast]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y1 [get_ports clk_fast]
