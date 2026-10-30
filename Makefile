PREFIX = $(HOME)/.local

test:
	sh test.sh

install:
	install -d $(PREFIX)/bin
	install -m 755 cinit $(PREFIX)/bin/cinit

uninstall:
	rm -f $(PREFIX)/bin/cinit

.PHONY: test install uninstall
