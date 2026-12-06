.PHONY: build build-themes build-decorations install install-libadwaita install-kvantum install-icons install-gdm apply apply-kvantum apply-icons rollback rollback-check uninstall uninstall-libadwaita uninstall-kvantum uninstall-icons uninstall-gdm package clean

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

install-icons: build-themes
	./scripts/install.sh --icons

install-gdm: build-themes
	./scripts/install-gdm.sh

apply:
	./scripts/apply.sh

apply-kvantum:
	./scripts/apply.sh --kvantum

apply-icons:
	./scripts/apply.sh --icons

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

uninstall-icons:
	./scripts/uninstall.sh --icons

uninstall-gdm:
	./scripts/uninstall-gdm.sh

package:
	./scripts/package.sh "$(VERSION)"

clean:
	rm -rf dist release
