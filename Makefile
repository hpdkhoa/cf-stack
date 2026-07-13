################################################################
# cf-stack Makefile — convenience targets
################################################################

PREFIX ?= /usr/local

.PHONY: help install check uninstall test doctor

help:
	@echo "cf-stack — available targets:"
	@echo "  make install      Install cf, cft, cfb, cfd into $(PREFIX)/bin"
	@echo "  make check        Dry-run the installer (no writes)"
	@echo "  make doctor       Verify the install is healthy"
	@echo "  make test         Run a smoke test on cfd against sample dirs"
	@echo "  make uninstall    Remove cf, cft, cfb, cfd from $(PREFIX)/bin"
	@echo
	@echo "Variables:"
	@echo "  PREFIX=$(PREFIX)  (override with: make install PREFIX=\$$HOME/.local)"

install:
	@PREFIX=$(PREFIX) ./install.sh

check:
	@PREFIX=$(PREFIX) ./install.sh --check

doctor:
	@cf doctor

test:
	@./tools/cf-discover/cfd doctor

uninstall:
	@echo "Removing cf, cft, cfb, cfd from $(PREFIX)/bin/"
	@for tool in cf cft cfb cfd; do \
	  if [ -e "$(PREFIX)/bin/$$tool" ]; then \
	    if [ -w "$(PREFIX)/bin/" ]; then rm -f "$(PREFIX)/bin/$$tool"; \
	    else sudo rm -f "$(PREFIX)/bin/$$tool"; fi; \
	    echo "  ✓ removed $$tool"; \
	  fi; \
	done
