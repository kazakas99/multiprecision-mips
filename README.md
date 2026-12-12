# multiprecision-mips

128 bitų sveikųjų skaičių sudėtis ir atimtis MIPS asembleriu, vykdoma MARS emuliatoriuje.

**Ataskaita (techninis pranešimas):** [docs/report.pdf](docs/report.pdf), šaltinis [docs/report.md](docs/report.md).

## Paleidimas (Linux: Ubuntu, Debian, Mint)

Reikia Java ir make:

    sudo apt install default-jre make

MARS 4.5 emuliatorius į repozitoriją neįtrauktas. Atsisiųskite `Mars4_5.jar` iš
https://github.com/dpetersanderson/MARS/releases ir įdėkite į `tools/` aplanką kaip `tools/Mars45.jar`.

Paleisti programą ir išsaugoti rezultatą viena komanda:

    make

arba

    ./run.sh

Rezultatas atspausdinamas ekrane ir išsaugomas `results/output.txt`. `make clean` ištrina rezultato failą.

Ataskaitos PDF iš naujo sugeneruojamas taip:

    sudo apt install pandoc texlive-xetex fonts-liberation fonts-dejavu
    make report

## Aplankai

| Kelias | Turinys |
|---|---|
| `src/multi.asm` | programos išeities tekstas |
| `docs/` | ataskaita (Markdown ir PDF) |
| `results/` | programos išvestys, Linux sesija, laiko matavimai |
| `screenshots/` | ekrano nuotraukos iš MARS |
| `Makefile`, `run.sh` | automatinis paleidimas |
