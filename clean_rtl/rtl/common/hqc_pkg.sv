// -----------------------------------------------------------------------------
// hqc_pkg : per-variant HQC parameters (hqc-1/128, hqc-3/192, hqc-5/256).
//
// Used by the top-level scaffold and the testbench. The synthesizable
// multiplier (hqc_sparse_mul) takes these as plain module parameters so it has
// NO package dependency -- keeping the Design Compiler analyze step minimal.
//
// Values copied verbatim from 2_C/hqc/src/ref/hqc-{1,3,5}/parameters.h.
// -----------------------------------------------------------------------------
package hqc_pkg;

    localparam int W = 64;  // dense-word width

    // variant selector: 1 -> hqc-128, 3 -> hqc-192, 5 -> hqc-256
    function automatic int hqc_N(input int v);
        case (v) 3: hqc_N = 35851; 5: hqc_N = 57637; default: hqc_N = 17669; endcase
    endfunction

    // NWORDS = ceil(N/64)
    function automatic int hqc_NWORDS(input int v);
        case (v) 3: hqc_NWORDS = 561; 5: hqc_NWORDS = 901; default: hqc_NWORDS = 277; endcase
    endfunction

    function automatic int hqc_OMEGA(input int v);    // weight of y
        case (v) 3: hqc_OMEGA = 100; 5: hqc_OMEGA = 131; default: hqc_OMEGA = 66; endcase
    endfunction

    function automatic int hqc_OMEGA_R(input int v);  // weight of r1,r2 = MAX_W
        case (v) 3: hqc_OMEGA_R = 114; 5: hqc_OMEGA_R = 149; default: hqc_OMEGA_R = 75; endcase
    endfunction

    function automatic int hqc_LOGN(input int v);     // ceil(log2 N)
        case (v) 3: hqc_LOGN = 16; 5: hqc_LOGN = 16; default: hqc_LOGN = 15; endcase
    endfunction

endpackage
