/* Decompressor and spill logic of the fetch unit: how a test reaches them. Not a
 * test: every compressed instruction is used once, with fixed values and no loop.
 *
 * The decompressor expands each 16-bit instruction into its 32-bit form before
 * decoding. The c. mnemonics force the 16-bit encoding; most compressed formats
 * reach only x8-x15 (s0, s1, a0-a5), and a0 holds the signature. The spill logic
 * fetches a 32-bit instruction that starts in the middle of a word, in two halves:
 * the xori at the end is placed so. Needs Zca and Zcb (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    .option push
    .option rvc
    SBST_SIG_INIT
    c.addi16sp sp, -16          /* stack frame: c.jal and c.jalr write ra */
    c.swsp  ra, 12(sp)
    c.li    a1, 13
    c.lui   a2, 5               /* 0x5000 */
    c.addi  a1, 7               /* 20 */
    c.mv    a3, a1
    c.add   a3, a2              /* 0x5014 */
    c.slli  a3, 4
    c.srli  a3, 1
    c.srai  a3, 1
    c.andi  a3, 0x1f
    SBST_SIG a3
    c.mv    a4, a2
    c.sub   a4, a1
    c.xor   a4, a1
    c.or    a4, a2
    c.and   a4, a1
    SBST_SIG a4
    c.addi4spn a4, sp, 4        /* a4 = sp + 4 */
    c.sw    a1, 0(a4)
    c.lw    a5, 0(a4)
    SBST_SIG a5
    c.swsp  a2, 0(sp)
    c.lwsp  a5, 0(sp)
    SBST_SIG a5
    c.sb    a3, 1(a4)           /* Zcb: byte and halfword loads and stores */
    c.sh    a2, 2(a4)
    c.lbu   a5, 1(a4)
    SBST_SIG a5
    c.lhu   a5, 2(a4)
    SBST_SIG a5
    c.lh    a5, 2(a4)
    SBST_SIG a5
    c.li    a5, -2
    c.zext.b a5
    c.not   a5
    SBST_SIG a5
    c.li    a5, 0               /* one bit for each instruction executed by mistake */
    c.beqz  a5, 1f
    c.addi  a5, 1
1:  c.bnez  a5, 2f
    c.j     3f
2:  c.addi  a5, 2
3:  c.jal   4f                  /* ra = the next instruction, skipped */
    c.addi  a5, 4
4:  la      a2, 5f
    c.jalr  a2
    c.addi  a5, 8               /* executed after c.jr returns */
    c.j     6f
5:  c.nop
    c.jr    ra
6:  SBST_SIG a5
    .balign 4
    c.nop
    xori    a5, a5, 0x555       /* 32 bits from the middle of a word: spill */
    SBST_SIG a5
    c.lwsp  ra, 12(sp)
    c.addi16sp sp, 16
    ret
    .option pop
SBST_END
