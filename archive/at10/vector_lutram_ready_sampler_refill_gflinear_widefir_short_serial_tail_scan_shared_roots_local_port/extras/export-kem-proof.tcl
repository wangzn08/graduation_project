open_checkpoint [lindex $argv 0]
write_verilog -mode funcsim -force kem-proof-funcsim.v
puts "KEM_NETLIST_EXPORTED"
