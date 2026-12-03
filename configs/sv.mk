# Base configuration plus supervisor mode and Sv32 virtual memory: instruction and
# data TLBs with 8 entries each, the hardware page table walker and the supervisor
# CSRs. Tests build page tables in their data section and run code in supervisor
# or user mode (sbst.inc).
CVW_CONFIG = syn_polito_rv32isv
