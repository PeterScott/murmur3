CC      ?= cc
AR      ?= ar
CFLAGS  ?= -O3 -Wall -Wextra
PICFLAG := -fPIC

UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
    SHLIB_EXT  := dylib
    SHLIB_FLAG := -dynamiclib
else
    SHLIB_EXT  := so
    SHLIB_FLAG := -shared
endif

BUILD_DIR  := build
STATIC_LIB := libmurmur3.a
SHARED_LIB := libmurmur3.$(SHLIB_EXT)

.PHONY: all static shared check clean

all: example tests static shared

$(BUILD_DIR):
	mkdir -p $@

$(BUILD_DIR)/murmur3.o: murmur3.c murmur3.h | $(BUILD_DIR)
	$(CC) $(CFLAGS) $(PICFLAG) -c $< -o $@

$(BUILD_DIR)/example.o: example.c murmur3.h | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/test.o: test.c murmur3.h | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

example: $(BUILD_DIR)/example.o $(BUILD_DIR)/murmur3.o
	$(CC) $(CFLAGS) $^ -o $@

tests: $(BUILD_DIR)/test.o $(BUILD_DIR)/murmur3.o
	$(CC) $(CFLAGS) $^ -o $@

check: tests
	./tests

static: $(STATIC_LIB)

$(STATIC_LIB): $(BUILD_DIR)/murmur3.o
	$(AR) rcs $@ $^

shared: $(SHARED_LIB)

$(SHARED_LIB): $(BUILD_DIR)/murmur3.o
	$(CC) $(SHLIB_FLAG) $< -o $@

clean:
	rm -rf example tests $(BUILD_DIR) *.a *.so *.dylib
