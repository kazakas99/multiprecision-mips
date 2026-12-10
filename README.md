# multiprecision-mips
Multiple-precision arithmetic in MIPS assembly, run in the MARS emulator

## Paleidimas (Linux: Ubuntu, Debian, Mint)

Reikia Java ir make:

```sh
sudo apt install default-jre make
```

Paleisti programa ir issaugoti rezultata viena komanda:

```sh
make
```

arba

```sh
./run.sh
```

Rezultatas atspausdinamas ekrane ir issaugomas `results/output.txt`.
`make clean` istrina rezultato faila.

MARS 4.5 emuliatorius į repozitoriją neįtrauktas, nes jį galima laisvai atsisiųsti. Atsisiųskite Mars4_5.jar iš https://github.com/dpetersanderson/MARS/releases ir įdėkite į tools/ aplanką kaip tools/Mars45.jar.