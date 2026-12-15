SHELL := /bin/bash
.SHELLFLAGS := -ec
.ONESHELL:
.DEFAULT_GOAL := up
.PHONY: docker-install docker-verify media-dirs up down check-root

MEDIA_PATH ?= /srv/storage/media
PUID ?= 1000
PGID ?= 1000

check-root:
	@if [ "$$(id -u)" -ne 0 ]; then echo "Ejecuta con sudo: sudo make $(MAKECMDGOALS)"; exit 1; fi

media-dirs: check-root
	mkdir -p $(MEDIA_PATH)/downloads
	chown -R $(PUID):$(PGID) $(MEDIA_PATH)

docker-install: check-root
	# Repositorio apt oficial de Docker (https://docs.docker.com/engine/install/ubuntu/#install-using-the-repository)
	apt update
	apt install -y ca-certificates curl
	install -m 0755 -d /etc/apt/keyrings
	curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
	chmod a+r /etc/apt/keyrings/docker.asc
	tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
	Types: deb
	URIs: https://download.docker.com/linux/ubuntu
	Suites: $$(. /etc/os-release && echo "$${UBUNTU_CODENAME:-$$VERSION_CODENAME}")
	Components: stable
	Architectures: $$(dpkg --print-architecture)
	Signed-By: /etc/apt/keyrings/docker.asc
	EOF
	apt update
	apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
	systemctl enable --now docker

docker-verify: check-root
	docker run --rm hello-world
	docker compose version

up:
	docker compose up -d

down:
	docker compose down
