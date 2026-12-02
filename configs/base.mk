# Base configuration: the core of the lab (RV32I + Zicsr, user mode, no caches,
# no PMP). CVW_CONFIG is its name in config/derivlist_polito.txt of CVW.
CVW_CONFIG = syn_polito_rv32e
MARCH      = rv32i_zicsr
MABI       = ilp32
# Extensions beyond RV32I that tests may require (REQUIRES in test.mk).
PROVIDES   = zicsr
