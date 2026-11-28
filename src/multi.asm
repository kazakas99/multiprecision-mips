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
