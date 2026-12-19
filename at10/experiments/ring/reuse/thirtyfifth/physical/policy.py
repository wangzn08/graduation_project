"""只对出现输出重连的路线保护驱动，不修改 RTL 或 STA 约束。"""
from pathlib import Path
import sys

PROTECTED = {'burst','lut','theta'}
GUARD = """
    # Vivado 2019.1 曾把忙态门控从输出端推到内部扇出。
    set ready_cell [get_cells -quiet cmd_ready_INST_0]
    set ready_net [get_nets -quiet cmd_ready]
    if {[llength $ready_cell] != 1 || [llength $ready_net] != 1} {error "cmd_ready driver missing"}
    set_property DONT_TOUCH TRUE $ready_cell
    set_property DONT_TOUCH TRUE $ready_net
    puts "CMD_READY_DRIVER_PROTECTED"
"""


def script(tag):
    base = Path(__file__).with_name('build.tcl').read_text()
    marker = '    opt_design\n'
    if tag in PROTECTED:
        if base.count(marker) != 1:
            raise ValueError('opt_design')
        base = base.replace(marker, marker+GUARD)
    return base


if __name__ == '__main__':
    sys.stdout.write(script(sys.argv[1]))
