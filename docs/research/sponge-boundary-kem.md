# Sponge-Only Hierarchy Boundary Diagnostic

sixspongekeep uses the original six-lane configuration and sampler, changing
only a keep_hierarchy="yes" module attribute on hqc_sponge_fast. The source
alternative is hqc_sponge_kept.sv. Other modules still use rebuilt hierarchy
and AreaOptimized_high, unlike the earlier whole-design preservation test.

Ten complete C KEM/FO cases pass at unchanged 3463/6441/9691 worst-case
clocks. Native synthesis is 24034 LUT / 14455 FF / 27 tiles / DSP0, 1189 LUT
above the original six-lane 22845. Sponge hierarchy LUT is 4519 versus 4720,
while own-sequencer LUT is 3265 versus 2415. A smaller number under Sponge
does not demonstrate complete-design savings. This configuration fails the
area screen and is not promoted or routed; no AT gain is claimed.

The independent wrappers use modelsim_filelist_kem_sixspongekeep.f, with
run_modelsim_multikem_sixspongekeep.ps1 and synth_sixspongekeep_kem.ps1/.tcl.
Source/native/C regression identity is archived under identities/sixspongekeep.
The default filelist, clean_rtl, C model and dirty user sequencer are unchanged.
