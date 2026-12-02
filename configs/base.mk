# Base configuration: the core of the lab (RV32I + Zicsr, user mode, no caches,
# no PMP). CVW_CONFIG is its name in config/derivlist_polito.txt of CVW, which
# also gives -march, -mabi and the extensions tests may require (make list).
CVW_CONFIG = syn_polito_rv32e
