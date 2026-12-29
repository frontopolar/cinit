PREFIX ?= $(HOME)/.local
bindir = $(DESTDIR)$(PREFIX)/bin

test:
	sh test.sh

test-compilers:
	$(MAKE) test CC=gcc
	$(MAKE) test CC=clang

install:
	install -d "$(bindir)"
	install -m 755 cinit "$(bindir)/cinit"

uninstall:
	rm -f "$(bindir)/cinit"

.PHONY: test test-compilers install uninstall
