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
	# Script oficial (https://docs.docker.com/engine/install/ubuntu/): descarga e instalación
	curl -fsSL https://get.docker.com -o $${TMPDIR:-/tmp}/get-docker.sh
	sh $${TMPDIR:-/tmp}/get-docker.sh
	rm -f $${TMPDIR:-/tmp}/get-docker.sh

docker-verify: check-root
	docker run --rm hello-world
	docker compose version

up:
	docker compose up -d

down:
	docker compose down
