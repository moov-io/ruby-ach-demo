VERSION := $(shell cat ./version | tr -d '\n')

.PHONY: build run

build:
	docker build --pull -t moov/ruby-ach-demo:$(VERSION) -f Dockerfile .
	docker tag moov/ruby-ach-demo:$(VERSION) moov/ruby-ach-demo:latest

# `make` tags moov/ruby-ach-demo:latest.
# Do not pass --build here. Compose reuses that image.
# CI runs `make`, then `make run`.
run:
	docker compose up --abort-on-container-exit --exit-code-from demo

# From https://github.com/genuinetools/img
.PHONY: AUTHORS
AUTHORS:
	@$(file >$@,# This file lists all individuals having contributed content to the repository.)
	@$(file >>$@,# For how it is generated, see `make AUTHORS`.)
	@echo "$(shell git log --format='\n%aN <%aE>' | LC_ALL=C.UTF-8 sort -uf)" >> $@
