# Truobox 1-Click apps
#   make build-n8n      build the n8n image on Proxmox (needs PKR_VAR_* env vars, see DEVELOPER-GUIDE.md)
#   make validate-n8n   validate the Packer template for n8n
#   make test-n8n       end-to-end test of the one-command installer in a container (needs Docker)
#   make lint           shellcheck every script
#   make docs           regenerate README.md and apps/*/README.md from app.json
#   make app NAME=foo   new app from _template/
.PHONY: init lint docs app

init:
	packer init packer/

build-%: init
	packer build -var app=$* packer/

validate-%: init
	packer validate -var app=$* packer/

test-%:
	docker run --rm --privileged -e CHECK -e WAIT -e E2E_SYSTEMD_SHIM -e TRUOBOX_LANG -v vpsapps-e2e-$*:/var/lib/docker -v "$(CURDIR)":/src:ro ubuntu:24.04 bash /src/tests/e2e.sh $*
	docker volume rm vpsapps-e2e-$*

lint:
	shellcheck -S warning install.sh tests/*.sh common/scripts/*.sh common/files/usr/local/bin/* \
		common/files/usr/local/lib/truobox/lib.sh \
		$(wildcard apps/*/scripts/*.sh) $(wildcard apps/*/files/usr/local/bin/*) \
		$(wildcard apps/*/files/var/lib/cloud/scripts/per-instance/*) \
		$(wildcard apps/*/files/etc/update-motd.d/*)

docs:
	node scripts/build-docs.mjs

app:
	@test -n "$(NAME)" || (echo "Uso: make app NAME=<app>" >&2; exit 1)
	@test ! -e apps/$(NAME) || (echo "apps/$(NAME) ya existe" >&2; exit 1)
	cp -r _template apps/$(NAME)
	mv apps/$(NAME)/scripts/010-myapp.sh apps/$(NAME)/scripts/010-$(NAME).sh
	mv apps/$(NAME)/files/opt/myapp apps/$(NAME)/files/opt/$(NAME)
	grep -rl myapp apps/$(NAME) | xargs sed -i 's/myapp/$(NAME)/g'
	@echo "Listo: apps/$(NAME). Edita app.json, files/ y scripts/, y corre make docs."
