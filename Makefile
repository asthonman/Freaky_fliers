CC ?= gcc
CFLAGS ?= -std=c11 -Wall -Wextra -Werror -Iinclude

.PHONY: all test clean

all: build/freaky_fliers

build/freaky_fliers: src/main.c src/platform.c include/ff/platform.h
	mkdir -p build
	$(CC) $(CFLAGS) -o $@ src/main.c src/platform.c

test: all
	./build/freaky_fliers
	python3 tools/identify_image.py --self-test

clean:
	rm -rf build
