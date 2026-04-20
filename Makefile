# Makefile fuer MAD8 DESY Edition
# Aufruf aus lmad8s/: make
# Ergebnis:           lmad8s/mad8s

  FCOMP  = gfortran
  FCOPTS = -std=legacy -no-pie -fno-f2c -fno-automatic -O1
  CC     = gcc
  CFLAGS = -g -ansi -Wall -D_SWAP_ -D_LINUX_ -D__LINUX__

  CERN = /usr/lib/x86_64-linux-gnu
  LIBS = $(CERN)/libmathlib.a $(CERN)/libpacklib.a $(CERN)/libkernlib.a -lX11

  S   = source
  AST = $(S)/astuce

# ---------------------------------------------------------------------------

all: mad8s

$(AST): $(S)/astuce.f
	$(FCOMP) $(FCOPTS) -o $(AST) $(S)/astuce.f

$(S)/gxx11.f: $(S)/gxx11.ss $(AST)
	$(AST) -s $(S)/gxx11.ss -f $(S)/gxx11.f -d fortran

$(S)/gxx11.o: $(S)/gxx11.f
	$(FCOMP) -c $(FCOPTS) -o $(S)/gxx11.o $(S)/gxx11.f

$(S)/gxx11c.c: $(S)/gxx11.ss $(AST)
	$(AST) -s $(S)/gxx11.ss -f $(S)/gxx11c.c -d c

$(S)/gxx11c.o: $(S)/gxx11c.c
	$(CC) $(CFLAGS) -c -o $(S)/gxx11c.o $(S)/gxx11c.c

$(S)/mad.standard.f: $(S)/mad8.ss $(AST)
	$(AST) -s $(S)/mad8.ss -f $(S)/mad.standard.f -d unix,standard,slac,desy

$(S)/mad.standard.o: $(S)/mad.standard.f
	$(FCOMP) $(FCOPTS) -c -o $(S)/mad.standard.o $(S)/mad.standard.f

mad8s: $(S)/mad.standard.o $(S)/gxx11.o $(S)/gxx11c.o $(S)/dict
	$(FCOMP) $(FCOPTS) -o mad8s \
		$(S)/mad.standard.o \
		$(S)/gxx11.o \
		$(S)/gxx11c.o \
		$(LIBS)
	@echo ""
	@echo "==> Build erfolgreich: mad8s"

# ---------------------------------------------------------------------------

clean:
	rm -f $(AST)
	rm -f $(S)/gxx11.f $(S)/gxx11.o
	rm -f $(S)/gxx11c.c $(S)/gxx11c.o
	rm -f $(S)/mad.standard.f $(S)/mad.standard.o
	rm -f mad8s
