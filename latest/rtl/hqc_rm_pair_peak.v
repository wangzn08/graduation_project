module hqc_rm_pair_peak (
	a,
	b,
	peak
);
	input wire signed [7:0] a;
	input wire signed [7:0] b;
	output wire [9:0] peak;
	wire [7:0] ma = (a[7] ? -a : a);
	wire [7:0] mb = (b[7] ? -b : b);
	wire difference = ((a[7] ^ b[7]) && (a != 0)) && (b != 0);
	wire positive = (difference ? a > 0 : !(a[7] || b[7]) && ((a != 0) || (b != 0)));
	wire [7:0] magnitude = ma + mb;
	assign peak = {magnitude, positive, difference};
endmodule
