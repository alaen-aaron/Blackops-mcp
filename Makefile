IMAGE ?= pentest-mcp-server:latest

.PHONY: build run shell test clean

build: ## Build the Docker image
	docker build -t $(IMAGE) .

run: ## Run the MCP server over stdio
	docker run --rm -i --network=host $(IMAGE)

shell: ## Open an interactive shell inside the image
	docker run --rm -it --network=host --entrypoint /bin/bash $(IMAGE)

test: ## Compile-check and validate configuration files
	python3 -m py_compile pentest_server.py
	python3 -c "import json,sys; json.load(open('opencode.json')); json.load(open('.opencode/package.json')); print('JSON OK')"

clean: ## Remove the local Docker image
	-docker rmi $(IMAGE)
