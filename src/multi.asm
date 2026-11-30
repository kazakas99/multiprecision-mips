# multi.asm - keliu zodziu (128 bitu) sveikuju skaiciu aritmetika MIPS
# Autorius: Edvin Katenel
#
# Ka daro programa:
#   Sudeda ir atima du 128 bitu skaicius be zenklo (A + B ir A - B)
#   ir atspausdina rezultatus sesioliktainiu formatu.
#
# Algoritmas:
#   Sudetis ir atimtis "stulpeliu", kaip mokykloje, tik vienas
#   "skaitmuo" yra 32 bitu zodis. Einama nuo jauniausio zodzio
#   prie vyriausio; sudedant i kita zodi perkeliama pernasa (carry),
#   atimant - skola (borrow).
#
# Skaiciu saugojimas:
#   Kiekvienas skaicius yra 4 zodziu (16 baitu) masyvas,
#   jauniausias zodis pirmas (zemiausiu adresu).
#
# Ypatumai:
#   MIPS neturi pernasos veliavos (carry flag) ir komandos "add with
#   carry", todel pernasa ir skola nustatomos rankiniu budu su sltu:
#   sudetyje pernasa yra, jei suma < vieno is demenu;
#   atimtyje skola yra, jei A[i] < B[i] arba tarpinis rezultatas < ankstesne skola.
#   Naudojamos addu/subu, kad perpildymas nesukeltu isimties.
#
# Ivestis:
#   Skaiciai A ir B, irasyti .data dalyje.
#
# Isvestis (MARS "Run I/O" lange):
#   A, B, A + B su galutine pernasa ir A - B su galutine skola.
#   Zodziai atskirti simboliu "_", vyriausias zodis pirmas.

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
