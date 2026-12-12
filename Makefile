# Makefile - paleidzia src/multi.asm MARS emuliatoriuje ir issaugo rezultata.
# Naudojimas:
#   make        - paleisti programa ir issaugoti rezultata i results/output.txt
#   make report - sugeneruoti docs/report.pdf is docs/report.md (pandoc + xelatex)
#   make clean  - istrinti results/output.txt ir docs/report.pdf
# Reikia: Java (Ubuntu/Debian/Mint: sudo apt install default-jre make)
# Ataskaitai: sudo apt install pandoc texlive-xetex texlive-lang-european fonts-liberation fonts-dejavu

MARS = tools/Mars45.jar
SRC  = src/multi.asm
OUT  = results/output.txt

REPORT_SRC = docs/report.md
REPORT_PDF = docs/report.pdf
# provide=* - babel ima lietuviu kalba is .ini failo, tad nereikia texlive-lang-european

.PHONY: all run report clean

all: run

run:
	mkdir -p results
	java -jar $(MARS) nc $(SRC) > $(OUT)
	cat $(OUT)
	@echo "Rezultatas issaugotas: $(OUT)"

report: $(REPORT_PDF)

$(REPORT_PDF): $(REPORT_SRC)
	pandoc $(REPORT_SRC) -o $(REPORT_PDF) --pdf-engine=xelatex \
		-V babeloptions=provide=*
	@echo "Ataskaita sugeneruota: $(REPORT_PDF)"

clean:
	rm -f $(OUT) $(REPORT_PDF)
