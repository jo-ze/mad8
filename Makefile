# Makefile fuer MAD8 DESY Edition
# Aufruf aus lmad8s/: make
# Ergebnis:           lmad8s/mad8s
#                     lmad8s/dict   (Kopie fuer Laufzeit)

  FCOMP  = gfortran
  FCOPTS = -std=legacy -no-pie -fno-f2c -fno-automatic -O1
  CC     = gcc

  UNAME_S := $(shell uname -s)
  ifeq ($(UNAME_S),Darwin)
    OSFLAGS  = -D_SWAP_ -D__MAC__
    X11FLAGS = -I/opt/X11/include -Wno-error=implicit-function-declaration
    X11LIBS  = -L/opt/X11/lib
  else
    OSFLAGS  = -D_SWAP_ -D_LINUX_ -D__LINUX__
    X11FLAGS =
    X11LIBS  =
  endif

  CFLAGS = -g -ansi -Wall -D_SWAP_ -D_LINUX_ -D__LINUX__ $(X11FLAGS)
  CERN = /home/johann/Software/cernlib/cernlib-2023.10.31.0/build
  LIBS = $(CERN)/mathlib/libmathlib.a \
         $(CERN)/packlib/libpacklib.a \
         $(CERN)/kernlib/libkernlib.a \
         $(X11LIBS) -lX11

  CFLAGS = -g -ansi -Wall $(OSFLAGS) $(X11FLAGS)

  S   = source
  OBJ = objects
  AST = $(OBJ)/astuce

  PATCHES = patches

# ---------------------------------------------------------------------------

all: dict mad8s

# Objekt-Verzeichnis anlegen
$(OBJ):
	mkdir -p $(OBJ)

# ---------------------------------------------------------------------------
# Patches
# ---------------------------------------------------------------------------

patch-16: $(S)/mad8.ss
	patch -p0 $(S)/mad8.ss < $(PATCHES)/mad8.ss_mad8.51.16wd_.patch
	@echo "==> Patch 8.51/16 (Decking) angewendet"

patch-17: $(S)/mad8.ss
	patch -p1 $(S)/mad8.ss < $(PATCHES)/mad8.ss_mad8.51.17mv_fixed.patch
	@echo "==> Patch 8.51/17 (Vogt) angewendet aber den hunk fail entfernt in dem orig patch"

patch-18:
	patch -p1 source/mad8.ss < $(PATCHES)/mad8.51.18.patch
	@echo "==> 8.51/18: Zemella - LCORRECT angewendet"

patch-19:
	patch -p1 source/mad8.ss < $(PATCHES)/mad8.51.19.patch
	@echo "==> 8.51/19: Amstutz - angewendet"

patch-20:
	patch -p1 source/mad8.ss < $(PATCHES)/mad8.ss_mad8.51.20jz_quadxy_and_others.patch
	patch -p1 source/dict < $(PATCHES)/dict_mad8.51.20.patch
	patch -p1 source/mad8.ss < $(PATCHES)/mad8.ss_mad8.51.20_370fix.patch
	@echo "==> 8.51/20: Zemella - QUADRUPOLEXY + Wiggler kx/ky + svattr fix angewendet + dict update that wiggler and quadxy and lcorr are working"
        

# ---------------------------------------------------------------------------
# ASTUCE Praeprozessor
# ---------------------------------------------------------------------------

$(AST): $(S)/astuce.f | $(OBJ)
	$(FCOMP) $(FCOPTS) -o $(AST) $(S)/astuce.f

# ---------------------------------------------------------------------------
# X11 Grafik
# ---------------------------------------------------------------------------

$(OBJ)/gxx11.f: $(S)/gxx11.ss $(AST)
	$(AST) -s $(S)/gxx11.ss -f $(OBJ)/gxx11.f -d fortran

$(OBJ)/gxx11.o: $(OBJ)/gxx11.f
	$(FCOMP) -c $(FCOPTS) -o $(OBJ)/gxx11.o $(OBJ)/gxx11.f

$(OBJ)/gxx11c.c: $(S)/gxx11.ss $(AST)
	$(AST) -s $(S)/gxx11.ss -f $(OBJ)/gxx11c.c -d c

$(OBJ)/gxx11c.o: $(OBJ)/gxx11c.c
	$(CC) $(CFLAGS) -c -o $(OBJ)/gxx11c.o $(OBJ)/gxx11c.c

# ---------------------------------------------------------------------------
# MAD8 Hauptprogramm
# ---------------------------------------------------------------------------

$(OBJ)/mad.standard.f: $(S)/mad8.ss $(AST)
	$(AST) -s $(S)/mad8.ss -f $(OBJ)/mad.standard.f -d unix,standard,slac,desy

$(OBJ)/mad.standard.o: $(OBJ)/mad.standard.f
	$(FCOMP) $(FCOPTS) -c -o $(OBJ)/mad.standard.o $(OBJ)/mad.standard.f

mad8s: $(OBJ)/mad.standard.o $(OBJ)/gxx11.o $(OBJ)/gxx11c.o
	$(FCOMP) $(FCOPTS) -o mad8s \
		$(OBJ)/mad.standard.o \
		$(OBJ)/gxx11.o \
		$(OBJ)/gxx11c.o \
		$(LIBS)
	@echo ""
	@echo "==> Build erfolgreich: mad8s"

# ---------------------------------------------------------------------------
# dict ins root kopieren (MAD8 sucht es im aktuellen Verzeichnis)
# ---------------------------------------------------------------------------

dict: $(S)/dict
	cp $(S)/dict dict
	@echo "==> dict ins root kopiert"

# ---------------------------------------------------------------------------

clean:
	rm -rf $(OBJ)
	rm -f mad8s dict
