.PHONY: build build-themes build-decorations install install-libadwaita install-kvantum apply apply-kvantum rollback rollback-check uninstall uninstall-libadwaita uninstall-kvantum clean

build: build-themes build-decorations

build-themes:
	./scripts/build.sh

build-decorations:
	./scripts/build-decorations.sh

install: build
	./scripts/install.sh

install-libadwaita: build
	./scripts/install.sh --libadwaita

install-kvantum: build
	./scripts/install.sh --kvantum

apply:
	./scripts/apply.sh

apply-kvantum:
	./scripts/apply.sh --kvantum

rollback:
	./scripts/rollback.sh

rollback-check:
	./scripts/rollback.sh --check

uninstall:
	./scripts/uninstall.sh

uninstall-libadwaita:
	./scripts/uninstall.sh --libadwaita

uninstall-kvantum:
	./scripts/uninstall.sh --kvantum

clean:
	rm -rf dist release
