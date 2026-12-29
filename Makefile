PREFIX = $(HOME)/.local

test:
	sh test.sh

test-compilers:
	$(MAKE) test CC=gcc
	$(MAKE) test CC=clang

install:
	install -d $(PREFIX)/bin
	install -m 755 cinit $(PREFIX)/bin/cinit

uninstall:
	rm -f $(PREFIX)/bin/cinit

.PHONY: test test-compilers install uninstall
