create_clock -name clk -period 6.667 [get_ports clk]
# OOC implementation needs an assumed global-clock insertion site to estimate
# clock delay and skew. This is not a board pin assignment.
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
