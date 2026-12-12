---
title: "Daugiažodė sveikųjų skaičių aritmetika MIPS architektūroje"
subtitle: "Techninis pranešimas"
author: "Edvin Katenel"
date: |
  | Vilniaus universitetas, Matematikos ir informatikos fakultetas
  | 2026 m. gruodis
header-includes:
  - \usepackage{xurl}
urlcolor: blue
lang: lt
papersize: a4
geometry: margin=2.5cm
fontsize: 12pt
mainfont: Liberation Serif
monofont: DejaVu Sans Mono
numbersections: true
abstract: |
  Pranešime aprašoma MIPS asemblerio programa, kuri sudeda ir atima du
  128 bitų sveikuosius skaičius be ženklo, naudodama klasikinius
  daugiažodės aritmetikos algoritmus. Kadangi MIPS architektūra neturi
  pernašos vėliavos, pernaša ir skola nustatomos palyginimo komanda
  `sltu`. Programa vykdyta MARS 4.5 emuliatoriuje Ubuntu 26.04 LTS
  sistemoje. Ji įvykdo 1788 instrukcijas, iš kurių didžiąją dalį sudaro
  rezultatų spausdinimas; vienas paleidimas emuliatoriuje trunka apie
  0,34 s, o teoriškai tas pats instrukcijų kiekis R2000 procesoriuje
  būtų įvykdytas per 0,12–0,22 ms.
---

# Įvadas

Daugiažodė (angl. *multiple-precision*) aritmetika yra skaičiavimas su
sveikaisiais skaičiais, kurie netelpa į vieną procesoriaus registrą. Toks
skaičius saugomas atmintyje kaip kelių mašininių žodžių seka, o
aritmetinės operacijos atliekamos žodis po žodžio, panašiai kaip
mokykloje skaičiuojama „stulpeliu“ (Knuth, 1997). Ji naudojama, pvz.,
kriptografijoje ir kompiuterinėje algebroje, kur reikia daug didesnių
skaičių, nei telpa į 32 ar 64 bitus (Wikipedia, 2026a).

Šio darbo tikslas buvo realizuoti daugiažodę sudėtį ir atimtį MIPS
architektūros asembleriu, paleisti programą emuliatoriuje, išmatuoti jos
vykdymą ir palyginti su teoriniu vykdymo laiku tikrame MIPS procesoriuje.

MIPS yra RISC tipo architektūra, sukurta devintajame dešimtmetyje; jos
registrai yra 32 bitų, o aritmetinės komandos dirba tik su registrais
(Patterson ir Hennessy, 2014). Programai rašyti ir vykdyti naudotas
mokomasis MARS emuliatorius, kuris yra laisvai platinama Java programa
(Sanderson ir Vollmar, 2014).

# Uždavinio formuluotė

Duoti du 128 bitų sveikieji skaičiai be ženklo $A$ ir $B$. Reikia
apskaičiuoti

$$S = (A + B) \bmod 2^{128}, \qquad D = (A - B) \bmod 2^{128}$$

ir nustatyti galutinę sudėties pernašą $c$ (lygią 1, jei $A + B \ge 2^{128}$)
bei galutinę atimties skolą $b$ (lygią 1, jei $A < B$). Rezultatai turi
būti atspausdinti šešioliktainiu formatu.

Kiekvienas skaičius vaizduojamas keturiais 32 bitų žodžiais, t. y. kaip
skaičius pozicinėje sistemoje su pagrindu $2^{32}$:

$$A = a_0 + a_1 \cdot 2^{32} + a_2 \cdot 2^{64} + a_3 \cdot 2^{96}, \qquad 0 \le a_i < 2^{32}.$$

Atmintyje jauniausias žodis $a_0$ saugomas žemiausiu adresu. Įvesties
skaičiai įrašomi programos duomenų dalyje:

```asm
A:  .word 0xFFFFFFFF, 0xFFFFFFFF, 0x00000001, 0x00000000
B:  .word 0x00000001, 0x00000000, 0x00000000, 0x00000000
```

# Analizė

## Algoritmas

Naudojami klasikiniai Knuth (1997, 4.3.1 skyrius) aprašyti algoritmai.
Sudėtis eina nuo jauniausio žodžio prie vyriausio:

$$s_i = (a_i + b_i + c_i) \bmod 2^{32}, \qquad
c_{i+1} = \left\lfloor \frac{a_i + b_i + c_i}{2^{32}} \right\rfloor,
\qquad c_0 = 0,$$

o galutinė pernaša yra $c = c_4$. Atimtis analogiška: žodis
$d_i = (a_i - b_i - b'_i) \bmod 2^{32}$, o skola $b'_{i+1} = 1$, jei
$a_i - b_i - b'_i < 0$. Abiejų algoritmų sudėtingumas yra $O(n)$, kur $n$
yra žodžių skaičius (šiuo atveju $n = 4$).

## Pernašos nustatymas be pernašos vėliavos

Daugelis architektūrų, pvz., Intel 8086, turi pernašos vėliavą ir
komandą „sudėti su pernaša“ (`ADC`), todėl daugiažodė sudėtis jose
užrašoma tiesiogiai. MIPS architektūra pernašos vėliavos neturi
(Patterson ir Hennessy, 2014), todėl pernašą reikia apskaičiuoti
programiškai.

Tam naudojama savybė: jei sudedant du skaičius be ženklo rezultatas
„persivertė“ per $2^{32}$, tai gautas 32 bitų rezultatas yra mažesnis už
kiekvieną iš dėmenų. Palyginimas be ženklo atliekamas komanda `sltu`
(*set on less than unsigned*), kuri įrašo 1, jei pirmasis operandas
mažesnis. Kadangi prie sumos dar pridedama ankstesnė pernaša, perpildymas
gali įvykti antrą kartą, todėl tikrinama du kartus:

```asm
addu  $t5, $t3, $t4    # s = a[i] + b[i]
sltu  $t6, $t5, $t3    # c1 = 1, jei s < a[i]
addu  $t7, $t5, $t0    # s = s + c
sltu  $t8, $t7, $t5    # c2 = 1, jei vėl perpildymas
or    $t0, $t6, $t8    # nauja pernaša
```

Abu perpildymai vienu metu įvykti negali, todėl `or` duoda teisingą
pernašą (0 arba 1). Atimtyje skola nustatoma analogiškai: $b'_{i+1} = 1$,
jei $a_i < b_i$ arba jei tarpinis skirtumas mažesnis už ankstesnę skolą.

Aritmetikai naudojamos komandos `addu` ir `subu`, nes `add` ir `sub`
perpildymo atveju sukelia išimtį, o šiame algoritme perpildymas yra
numatyta situacija.

## Programos struktūra

Programa `src/multi.asm` suskaidyta į tris procedūras, kviečiamas
komanda `jal` ir grįžtančias komanda `jr $ra`:

| Procedūra | Veiksmas | Parametrai ir rezultatas |
|---|---|---|
| `add128` | $C = X + Y$ | `$a0`, `$a1`, `$a2` – adresai; `$v0` – pernaša |
| `sub128` | $C = X - Y$ | tie patys; `$v0` – skola |
| `print128` | spausdina skaičių | `$a0` – adresas |

Procedūros naudoja tik laikinus registrus `$t0`–`$t9`, todėl pagrindinės
programos reikšmės registruose `$s0` ir `$s1` išlieka.

MARS sisteminis kvietimas 34 (spausdinti šešioliktainiu formatu) prie
kiekvieno žodžio prideda priešdėlį `0x`, todėl `print128` skaitmenis
spausdina pati: iš kiekvieno žodžio komanda `srl` po 4 bitus išskiria
šešioliktainį skaitmenį ir paverčia jį simboliu. Žodžiai atskiriami
simboliu `_`.

## Dydžio ir greičio kompromisas

Galimi keli pakeitimai, kurie programą pagreitintų jos dydžio sąskaita
arba atvirkščiai:

- **Ciklo išskleidimas.** Sudėties ir atimties ciklai per 4 žodžius
  galėtų būti surašyti be ciklo. Tai sutaupytų skaitliuko keitimą,
  palyginimą ir šuolį (apie 3 instrukcijas per iteraciją), bet kodas būtų
  maždaug keturis kartus ilgesnis ir nebeprisitaikytų prie kito žodžių
  skaičiaus.
- **Skaitmenų lentelė.** Šešioliktainis skaitmuo dabar verčiamas simboliu
  palyginimu ir šuoliu. Naudojant 16 baitų lentelę `"0123456789ABCDEF"`,
  šuolio neliktų, bet programa užimtų daugiau atminties.
- **Rodyklių didinimas.** `add128` kiekvienoje iteracijoje adresą
  skaičiuoja iš bazės ir poslinkio. Tiesiogiai didinant parametrų
  registrus, kiekviena iteracija sutrumpėtų keliomis instrukcijomis, bet
  procedūra pakeistų savo parametrų reikšmes.

# Rezultatai

## Paleidimo aplinka

Programa vykdyta MARS 4.5 emuliatoriumi komandinės eilutės režimu
(`java -jar tools/Mars45.jar nc src/multi.asm`). Paleidimas automatizuotas
`Makefile` failu (`make`) ir skriptu `run.sh`. Naudota aplinka:

| Komponentas | Versija |
|---|---|
| Procesorius | AMD Ryzen 5 5600 (6 branduoliai) |
| Operacinė sistema | Ubuntu 26.04.1 LTS per WSL 2 (Windows), branduolys 6.18.33.2 |
| Java | OpenJDK 25.0.5.1 |
| Emuliatorius | MARS 4.5 |

Visa darbo sesija su komandomis įrašyta faile `results/linux_run.txt`.

## Testai

Programa patikrinta su skaičiais, kurie apima kraštutinius atvejus:
pernašą per kelis žodžius, galutinę pernašą ir galutinę skolą. Teisingi
atsakymai apskaičiuoti nepriklausomai (Python kalba, `(a + b) % 2**128`).
Visais atvejais programos rezultatai sutapo su laukiamais:

| Testas | $A$ | $B$ | $A + B$ | $c$ | $A - B$ | $b$ |
|---|---|---|---|---|---|---|
| Pernaša per kelis žodžius | $2^{65}-1$ | 1 | $2^{65}$ | 0 | $2^{65}-2$ | 0 |
| Galutinė pernaša | $2^{128}-1$ | 1 | 0 | 1 | $2^{128}-2$ | 0 |
| Galutinė skola | 0 | 1 | 1 | 0 | $2^{128}-1$ | 1 |

Pirmojo testo programos išvestis:

```
A     = 0x00000000_00000001_FFFFFFFF_FFFFFFFF
B     = 0x00000000_00000000_00000000_00000001
A + B = 0x00000000_00000002_00000000_00000000   (pernasa: 0)
A - B = 0x00000000_00000001_FFFFFFFF_FFFFFFFE   (skola: 0)
```

## Vykdymo laikas ir instrukcijų skaičius

Laikas matuotas komanda `time` (įrašas `results/timing.txt`). Trys
paleidimai truko 0,345 s, 0,332 s ir 0,334 s, vidurkis **0,337 s**.
Pirmasis paleidimas po Java įdiegimo truko 0,690 s, nes Java kūrė
nustatymų katalogą; jis į vidurkį neįtrauktas.

MARS parinktimi `ic` išmatuota, kad programa įvykdo **1788 instrukcijas**.
Apytikslis įvertinimas iš kodo rodo, kad sudėtis ir atimtis kartu
sudaro tik apie 120 instrukcijų (~7 %), o daugiau nei 1300 instrukcijų
(~75 %) tenka `print128` procedūrai: 4 skaičiai × 4 žodžiai × 8
skaitmenys, po maždaug 10 instrukcijų kiekvienam skaitmeniui.

## Palyginimas su tikru procesoriumi

Pirmasis komercinis MIPS procesorius R2000 (1986 m.) buvo gaminamas
8,3, 12,5 ir 15 MHz dažnio, o 12,5 MHz versija vykdė 8–10 milijonų
instrukcijų per sekundę (Wikipedia, 2026b). Laikant, kad viena
instrukcija trunka vieną taktą, 1788 instrukcijos būtų įvykdytos per
$1788 / 15 \cdot 10^{6} \approx 0{,}12$ ms (15 MHz) arba
$1788 / 8{,}3 \cdot 10^{6} \approx 0{,}22$ ms (8,3 MHz).

Emuliatoriuje matuotas laikas (≈ 337 ms) yra apie 1500–2800 kartų
ilgesnis. Šis santykis nėra tikrasis emuliacijos greitis: beveik visą
laiką užima Java virtualios mašinos paleidimas, MARS įkėlimas ir
programos asembliavimas, o pačių 1788 instrukcijų interpretavimas
šiuolaikiniame procesoriuje trunka daug trumpiau. Be to, teorinis
įvertinimas neapima sisteminių kvietimų, kuriuos tikrame kompiuteryje
vykdytų operacinė sistema.

# Išvados

1. Daugiažodę sudėtį ir atimtį MIPS architektūroje galima realizuoti
   efektyviai ir be pernašos vėliavos: pernašai ir skolai nustatyti
   pakanka dviejų `sltu` komandų ir vienos `or` komandos kiekvienam
   žodžiui.
2. Programos vykdymo laiką lemia ne pati aritmetika (~7 % instrukcijų),
   o rezultatų spausdinimas (~75 %). Todėl prasmingiausias optimizavimas
   būtų spausdinimo procedūros pagreitinimas, pvz., skaitmenų lentele.
3. Emuliatoriaus vykdymo laiką (≈ 0,34 s) beveik visą sudaro paleidimo
   išlaidos; tikras 1986 m. R2000 procesorius tas pačias instrukcijas
   įvykdytų per 0,12–0,22 ms.
4. Naudojant ciklus ir procedūras, programa lengvai pritaikoma bet kokio
   ilgio skaičiams: pakanka pakeisti žodžių skaičių.

# Literatūra {.unnumbered}

Knuth, D. E. (1997) *The Art of Computer Programming, Volume 2:
Seminumerical Algorithms*. 3rd edn. Reading, MA: Addison-Wesley.

Patterson, D. A. ir Hennessy, J. L. (2014) *Computer Organization and
Design: The Hardware/Software Interface*. 5th edn. Waltham, MA: Morgan
Kaufmann.

Sanderson, P. ir Vollmar, K. (2014) *MARS (MIPS Assembler and Runtime
Simulator), versija 4.5*. URL: <https://dpetersanderson.github.io/>
[žiūrėta 2026-11-28].

Wikipedia (2026a) *Arbitrary-precision arithmetic*. URL: <https://en.wikipedia.org/wiki/Arbitrary-precision_arithmetic>
[žiūrėta 2026-12-11, permalink:
<https://en.wikipedia.org/w/index.php?title=Arbitrary-precision_arithmetic&oldid=1388917992>].

Wikipedia (2026b) *R2000 microprocessor*. URL: <https://en.wikipedia.org/wiki/R2000_microprocessor>
[žiūrėta 2026-12-11, permalink:
<https://en.wikipedia.org/w/index.php?title=R2000_microprocessor&oldid=1367024586>].
