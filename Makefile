.PHONY: build install install-libadwaita apply rollback rollback-check uninstall uninstall-libadwaita clean

build:
	./scripts/build.sh

install: build
	./scripts/install.sh

install-libadwaita: build
	./scripts/install.sh --libadwaita

apply:
	./scripts/apply.sh

rollback:
	./scripts/rollback.sh

rollback-check:
	./scripts/rollback.sh --check

uninstall:
	./scripts/uninstall.sh

uninstall-libadwaita:
	./scripts/uninstall.sh --libadwaita

clean:
	rm -rf dist release
