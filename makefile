CFLAGS = -O3 -Wall

.PHONY: all clean tests

all: example
example: example.o murmur3.o
tests: test.o murmur3.o
	$(CC) $^ -o $@
	./tests

static:
	mkdir -p build
	$(CC)  -c murmur3.c -O3 -o build/murmur3.o
	ar rcs libmurmur3.a build/murmur3.o

shared: murmur3.c murmur3.h
	$(CC) -fPIC -O3 -c murmur3.c
	$(CC) -shared -Wl,--export-dynamic murmur3.o -o libmurmur3.so

clean:
	rm -rf example *.o *.so
