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

        la    $a0, msgS             # teksto "A + B = 0x" adresas
        li    $v0, 4                # syscall 4 - spausdinti eilute
        syscall                     # spausdinam
        la    $a0, SUM              # SUM adresas
        jal   print128              # spausdinam suma
        la    $a0, msgC             # teksto "(pernasa: " adresas
        li    $v0, 4                # syscall 4 - spausdinti eilute
        syscall                     # spausdinam
        move  $a0, $s0              # pernasa (0 arba 1)
        li    $v0, 1                # syscall 1 - spausdinti sveika skaiciu
        syscall                     # spausdinam
        la    $a0, rpar             # teksto ")\n" adresas
        li    $v0, 4                # syscall 4 - spausdinti eilute
        syscall                     # spausdinam

        la    $a0, msgD             # teksto "A - B = 0x" adresas
        li    $v0, 4                # syscall 4 - spausdinti eilute
        syscall                     # spausdinam
        la    $a0, DIF              # DIF adresas
        jal   print128              # spausdinam skirtuma
        la    $a0, msgP             # teksto "(skola: " adresas
        li    $v0, 4                # syscall 4 - spausdinti eilute
        syscall                     # spausdinam
        move  $a0, $s1              # skola (0 arba 1)
        li    $v0, 1                # syscall 1 - spausdinti sveika skaiciu
        syscall                     # spausdinam
        la    $a0, rpar             # teksto ")\n" adresas
        li    $v0, 4                # syscall 4 - spausdinti eilute
        syscall                     # spausdinam

        li    $v0, 10               # syscall 10 - baigti programa
        syscall                     # baigiam

# add128: C = X + Y (128 bitu).  $a0 = X, $a1 = Y, $a2 = C.  Grazina $v0 = pernasa.
add128:
        li    $t0, 0                # pernasa = 0
        li    $t1, 0                # poslinkis baitais (zodzio indeksas * 4)
add_loop:
        addu  $t2, $a0, $t1         # X[i] adresas
        lw    $t3, 0($t2)           # $t3 = X[i]
        addu  $t2, $a1, $t1         # Y[i] adresas
        lw    $t4, 0($t2)           # $t4 = Y[i]
        addu  $t5, $t3, $t4         # $t5 = X[i] + Y[i] (be perpildymo isimties)
        sltu  $t6, $t5, $t3         # pernasa1 = 1, jei suma mazesne uz X[i]
        addu  $t7, $t5, $t0         # pridedam ankstesne pernasa
        sltu  $t8, $t7, $t5         # pernasa2 = 1, jei vel persipyle
        or    $t0, $t6, $t8         # nauja pernasa = pernasa1 | pernasa2
        addu  $t2, $a2, $t1         # C[i] adresas
        sw    $t7, 0($t2)           # C[i] = rezultatas
        addiu $t1, $t1, 4           # pereinam prie kito zodzio
        slti  $t9, $t1, 16          # ar dar liko zodziu (poslinkis < 16)?
        bne   $t9, $zero, add_loop  # jei taip - kartojam
        move  $v0, $t0              # grazinam galutine pernasa
        jr    $ra                   # griztam is funkcijos

# sub128: C = X - Y (128 bitu).  $a0 = X, $a1 = Y, $a2 = C.  Grazina $v0 = skola.
sub128:
        li    $t0, 0                # skola = 0
        li    $t1, 0                # poslinkis baitais
sub_loop:
        addu  $t2, $a0, $t1         # X[i] adresas
        lw    $t3, 0($t2)           # $t3 = X[i]
        addu  $t2, $a1, $t1         # Y[i] adresas
        lw    $t4, 0($t2)           # $t4 = Y[i]
        subu  $t5, $t3, $t4         # $t5 = X[i] - Y[i] (be perpildymo isimties)
        sltu  $t6, $t3, $t4         # skola1 = 1, jei X[i] < Y[i]
        subu  $t7, $t5, $t0         # atimam ankstesne skola
        sltu  $t8, $t5, $t0         # skola2 = 1, jei tarpinis < skola
        or    $t0, $t6, $t8         # nauja skola = skola1 | skola2
        addu  $t2, $a2, $t1         # C[i] adresas
        sw    $t7, 0($t2)           # C[i] = rezultatas
        addiu $t1, $t1, 4           # pereinam prie kito zodzio
        slti  $t9, $t1, 16          # ar dar liko zodziu?
        bne   $t9, $zero, sub_loop  # jei taip - kartojam
        move  $v0, $t0              # grazinam galutine skola
        jr    $ra                   # griztam is funkcijos

# print128: spausdina 128 bitu skaiciu sesioliktainiu, vyriausias zodis pirmas
# $a0 = skaiciaus adresas
print128:
        addi  $t0, $a0, 12          # $t0 = vyriausio zodzio adresas
        li    $t1, 4                # $t1 = kiek zodziu spausdinti
p_word:
        lw    $t2, 0($t0)           # $t2 = spausdinamas zodis
        li    $t3, 8                # $t3 = 8 hex skaitmenys zodyje
p_digit:
        srl   $t4, $t2, 28          # $t4 = virsutiniai 4 bitai (vienas hex skaitmuo)
        sll   $t2, $t2, 4           # pastumiam zodi, kad kitas skaitmuo butu virsuje
        addi  $t4, $t4, 48          # skaicius -> simbolis ('0' = 48)
        ble   $t4, 57, p_out        # jei '0'..'9', spausdinti
        addi  $t4, $t4, 7           # kitaip 'A'..'F' (58 + 7 = 65 = 'A')
p_out:
        move  $a0, $t4              # $a0 = simbolis
        li    $v0, 11               # syscall 11 - spausdinti simboli
        syscall                     # spausdinam skaitmeni
        addi  $t3, $t3, -1          # vienu skaitmeniu maziau
        bnez  $t3, p_digit          # kartoti, kol liko skaitmenu
        addi  $t0, $t0, -4          # pereiti prie jaunesnio zodzio
        addi  $t1, $t1, -1          # vienu zodziu maziau
        beqz  $t1, p_end            # jei zodziu nebeliko, baigti
        la    $a0, sep              # skirtuko "_" adresas
        li    $v0, 4                # syscall 4 - spausdinti eilute
        syscall                     # spausdinam "_"
        j     p_word                # spausdinti kita zodi
p_end:
        jr    $ra                   # grizti is proceduros