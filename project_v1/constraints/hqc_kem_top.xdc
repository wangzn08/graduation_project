# Temporary 10 MHz area-estimation clock. Restore a 20.000 ns period for the
# 50 MHz timing-closure pass after the area baseline is accepted.
create_clock -name clk -period 100.000 [get_ports clk]
# OOC implementation needs an assumed global-clock insertion site to estimate
# clock delay and skew. This is not a board pin assignment.
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
