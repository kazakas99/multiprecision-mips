# Makefile - paleidzia src/multi.asm MARS emuliatoriuje ir issaugo rezultata.
# Naudojimas:
#   make        - paleisti programa ir issaugoti rezultata i results/output.txt
#   make clean  - istrinti results/output.txt
# Reikia: Java (Ubuntu/Debian/Mint: sudo apt install default-jre make)

MARS = tools/Mars45.jar
SRC  = src/multi.asm
OUT  = results/output.txt

.PHONY: all run clean

all: run

run:
	mkdir -p results
	java -jar $(MARS) nc $(SRC) > $(OUT)
	cat $(OUT)
	@echo "Rezultatas issaugotas: $(OUT)"

clean:
	rm -f $(OUT)
