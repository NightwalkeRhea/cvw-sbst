# Base configuration plus the M extension (multiply and divide, the divider
# computing 2 bits per cycle). CVW_CONFIG is its name in config/derivlist_polito.txt.
CVW_CONFIG = syn_polito_rv32im
MARCH      = rv32im_zicsr
MABI       = ilp32
# Extensions beyond RV32I that tests may require (REQUIRES in test.mk).
PROVIDES   = zicsr m zmmul
