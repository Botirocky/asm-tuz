all: tuz megoszt

%: %.s
	as -o $@.o $<
	ld -s -o $@ $@.o
	rm -f $@.o

clean:
	rm -f tuz megoszt *.o
