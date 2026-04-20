
  SYS=linux
  FCOMP=gfortran
  FCOPTS=-std=legacy -no-pie -fno-f2c -fno-automatic -O1
  CERN=/usr/lib/x86_64-linux-gnu/
  LIBS=$(CERN)libmathlib.a $(CERN)libpacklib.a $(CERN)libkernlib.a -lX11


  CC=gcc

  AST=./astuce


astuce: astuce.f
	$(FCOMP) $(FCOPTS) -o astuce astuce.f $(ASTLIB)

gxx11.f: gxx11.ss astuce
	$(AST) -s gxx11.ss -f gxx11.f -d fortran

gxx11.o: gxx11.f
	$(FCOMP) -c $(FCOPTS) gxx11.f

gxx11c.c: gxx11.ss astuce
	$(AST) -s gxx11.ss -f gxx11c.c -d c

gxx11c.o: gxx11c.c
	$(CC) $(GCC_FLAGS) -c gxx11c.c	

#mad8.ss:
#	tar xfzO $(MPACK) madpackage/mad8.ss > mad8.ss
#	patch -p0 mad8.ss <  files/mad8.ss_mad8.51.17mv_.patch

mad.standard.f: mad8.ss astuce
	$(AST) -s mad8.ss -f mad.standard.f -d unix,standard,slac,desy


mad.standard.o: mad.standard.f
	$(FCOMP)  $(FCOPTS) -c -o mad.standard.o mad.standard.f 


mad.standard: mad.standard.o gxx11.o gxx11c.o dict
	$(FCOMP) $(FCOPTS) -o mad.standard mad.standard.o gxx11.o gxx11c.o $(LIBS)



clean:
	rm -f mad.standard mad.standard.o gxx11.o gxx11c.o mad.standard.f gxx11.f gxx11c.c mad8s astuce
