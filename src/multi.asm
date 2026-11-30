# multi.asm - kelių žodžių (128 bitų) sveikųjų skaičių aritmetika MIPS.
# Skaičiai saugomi kaip 4 žodžių masyvai, jauniausias žodis pirmas.
# Įvestis: skaičiai A ir B .data dalyje.
# Išvestis: A+B ir A-B šešioliktainiu formatu (Run I/O lange).

.data
A:    .word 0xFFFFFFFF, 0xFFFFFFFF, 0x00000001, 0x00000000  # A (jauniausias zodis pirmas)
B:    .word 0x00000001, 0x00000000, 0x00000000, 0x00000000  # B = 1
SUM:  .space 16                                             # vieta A+B (4 zodziai)
DIF:  .space 16                                             # vieta A-B (4 zodziai)
msgA: .asciiz "A     = 0x"                                  # A antraste
msgB: .asciiz "B     = 0x"                                  # B antraste
msgS: .asciiz "A + B = 0x"                                  # sumos antraste
msgD: .asciiz "A - B = 0x"                                  # skirtumo antraste
msgC: .asciiz "   (pernasa: "                               # galutines pernasos tekstas
msgP: .asciiz "   (skola: "                                 # galutines skolos tekstas
rpar: .asciiz ")\n"                                         # uzdaranti skliausta ir nauja eilute
nl:   .asciiz "\n"                                          # nauja eilute
sep:  .asciiz "_"                                           # skirtukas tarp zodziu


.text
.globl main                         # programos pradzios zyme matoma MARS
main:
        la    $a0, A                # $a0 = A adresas
        la    $a1, B                # $a1 = B adresas
        la    $a2, SUM              # $a2 = rezultato SUM adresas
        jal   add128                # SUM = A + B, $v0 = pernasa
        move  $s0, $v0              # issaugom galutine pernasa

        la    $a0, A                # $a0 = A adresas
        la    $a1, B                # $a1 = B adresas
        la    $a2, DIF              # $a2 = rezultato DIF adresas
        jal   sub128                # DIF = A - B, $v0 = skola
        move  $s1, $v0              # issaugom galutine skola
        
        la    $a0, msgA             # teksto "A = 0x" adresas
        li    $v0, 4                # syscall 4 - spausdinti eilute
        syscall                     # spausdinam
        la    $a0, A                # A adresas
        jal   print128              # spausdinam A sesioliktainiu
        la    $a0, nl               # naujos eilutes adresas
        li    $v0, 4                # syscall 4 - spausdinti eilute
        syscall                     # spausdinam

        la    $a0, msgB             # teksto "B = 0x" adresas
        li    $v0, 4                # syscall 4 - spausdinti eilute
        syscall                     # spausdinam
        la    $a0, B                # B adresas
        jal   print128              # spausdinam B sesioliktainiu
        la    $a0, nl               # naujos eilutes adresas
        li    $v0, 4                # syscall 4 - spausdinti eilute
        syscall                     # spausdinam
