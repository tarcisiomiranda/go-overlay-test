.PHONY: build build-alpine build-ubuntu run stop clean logs restart dev help

# Variables
IMAGE_NAME := go-overlay-stack-python
CONTAINER_NAME := meu-app
PORT_FRONTEND := 3000
PORT_BACKEND := 8000
PORT_PROXY := 8080
DOCKERFILE ?= Dockerfile

# Default target
.DEFAULT_GOAL := help

## help: Show this help message
help:
	@echo "Available targets:"
	@echo ""
	@grep -E '^## ' $(MAKEFILE_LIST) | sed 's/^## /  /'
	@echo ""

## build: Build the container image using podman (default: Ubuntu)
build:
	@echo "Building image $(IMAGE_NAME) using $(DOCKERFILE)..."
	podman build --layers -t $(IMAGE_NAME) -f $(DOCKERFILE) .
	@echo "Build complete!"

## build-alpine: Build the container image using Alpine Linux
build-alpine:
	@echo "Building image $(IMAGE_NAME) using Alpine Linux..."
	podman build --layers -t $(IMAGE_NAME) -f Dockerfile.alpine .
	@echo "Build complete!"

## build-ubuntu: Build the container image using Ubuntu (explicit)
build-ubuntu:
	@echo "Building image $(IMAGE_NAME) using Ubuntu..."
	podman build --layers -t $(IMAGE_NAME) -f Dockerfile .
	@echo "Build complete!"

## run: Run the container using podman (foreground mode)
run:
	@echo "Starting container $(CONTAINER_NAME)..."
	@echo "Access the app at: http://localhost:$(PORT_PROXY)"
	@echo "Frontend (Bun): http://localhost:$(PORT_FRONTEND)"
	@echo "Backend API: http://localhost:$(PORT_BACKEND)"
	@echo ""
	podman run --replace \
		-p $(PORT_PROXY):8080 \
		-p $(PORT_FRONTEND):3000 \
		-p $(PORT_BACKEND):8000 \
		--name $(CONTAINER_NAME) \
		$(IMAGE_NAME)

## stop: Stop and remove the container
stop:
	@echo "Stopping container $(CONTAINER_NAME)..."
	-podman stop $(CONTAINER_NAME)
	-podman rm $(CONTAINER_NAME)
	@echo "Container stopped and removed!"

## logs: Show container logs
logs:
	podman logs -f $(CONTAINER_NAME)

## logs-tail: Show last 50 lines of container logs
logs-tail:
	podman logs --tail 50 $(CONTAINER_NAME)

## restart: Restart the container (rebuild and run)
restart: stop build run

## clean: Remove container and image
clean: stop
	@echo "Removing image $(IMAGE_NAME)..."
	-podman rmi $(IMAGE_NAME)
	@echo "Cleanup complete!"

## dev: Build and run (quick dev cycle)
dev: build run logs

## inspect: Inspect the running container
inspect:
	podman inspect $(CONTAINER_NAME)

## shell: Open a shell in the running container
shell:
	@podman exec -it $(CONTAINER_NAME) /bin/sh || podman exec -it $(CONTAINER_NAME) /bin/bash

## ps: Show running containers
ps:
	podman ps -a | grep -E "CONTAINER ID|$(CONTAINER_NAME)" || podman ps -a

## images: List images
images:
	podman images | grep -E "REPOSITORY|$(IMAGE_NAME)" || podman images

## health: Check container health and endpoints
health:
	@echo "Checking container status..."
	@podman ps -f name=$(CONTAINER_NAME) --format "Status: {{.Status}}"
	@echo ""
	@echo "Testing endpoints..."
	@echo -n "Backend health: "
	@curl -s http://localhost:$(PORT_BACKEND)/api/health || echo "Failed"
	@echo ""
	@echo -n "Frontend: "
	@curl -s -o /dev/null -w "HTTP %{http_code}" http://localhost:$(PORT_FRONTEND) || echo "Failed"
	@echo ""

## prune: Clean up unused images and containers
prune:
	@echo "Pruning unused images and containers..."
	podman container prune -f
	podman image prune -f
	@echo "Prune complete!"
