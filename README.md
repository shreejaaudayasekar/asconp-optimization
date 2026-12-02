# ASCON-128 Permutation (`asconp`) Optimization

SystemVerilog implementation and verification of an optimized ASCON 320-bit permutation core (`asconp_optimized.sv`) developed for Dr. Baibhab Chatterjee.

## Key Optimizations
- **Merged Pre-Chi Round-Constant Addition:** Folds the round-constant bit (`t[i]`) directly into the pre-Chi affine stage rather than using a separate round-constant addition step, reducing logic depth per round.
- **Shared Conjunction Terms (`c0`–`c4`):** Factors and shares common conjunction terms across bit-slices inside the Chi layer to reduce redundant gates and dynamic switching activity.
- **Encryption & Decryption Impact:** Because both encryption and decryption execute through the same 320-bit `asconp` permutation core across initialization, associated data, payload processing, and finalization, both modes preserve bit-exact state transitions while benefiting from reduced redundant logic and switching activity.

## Verification & Environment Status
- **Functional Simulation:** Verified in **Icarus Verilog 12.0** across **1,011,000** simulation ticks (`1ps` timescale).
- **Synthesis & Remote Desktop Status:** `dc_shell` / `genus` were not available on `linux.ece.ufl.edu` or `ece-lnx-07`, and RealVNC `:42` encountered authentication / security-failure blocks, so post-synthesis power and $F_{\max}$ results could not be extracted.

## Repository Files
- `asconp_optimized.sv` — Optimized ASCON 320-bit permutation core (`asconp`)
- `config_core.sv` — Core configuration parameters (`UROL`, etc.)
- `config_v1.sv` — Variant configuration definitions
- `tb.sv` — SystemVerilog testbench
