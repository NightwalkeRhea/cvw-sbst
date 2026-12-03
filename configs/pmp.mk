# Base configuration plus physical memory protection (PMP) with 16 entries: one
# checker on instruction fetch and one on data accesses. Tests program the PMP
# CSRs (pmpcfg0-3, pmpaddr0-15) and run code in user mode (sbst.inc).
CVW_CONFIG = syn_polito_rv32ipmp
