tuz: tuz.s
	as -o tuz.o tuz.s
	ld -s -o tuz tuz.o
	rm -f tuz.o

clean:
	rm -f tuz tuz.o
