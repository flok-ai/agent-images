.PHONY: build check check-smoke check-runtime-config check-entrypoint

build:
	docker build --platform linux/amd64 -t agent-base:dev .

check: build
	$(MAKE) check-smoke check-runtime-config check-entrypoint

check-smoke:
	docker run \
	  --rm \
	  --network none \
	  --platform linux/amd64 \
	  agent-base:dev sh /usr/local/bin/agent-image-smoke-test

check-runtime-config:
	docker run \
	  --rm \
	  -i \
	  --network none \
	  --platform linux/amd64 \
	  agent-base:dev python3 - < scripts/check-runtime-config.py

check-entrypoint:
	docker run \
	  --rm \
	  -i \
	  --network none \
	  --platform linux/amd64 \
	  -v "$(CURDIR)/scripts/stub-token-broker.js:/tmp/stub-token-broker.js:ro" \
	  agent-base:dev sh -s < scripts/check-entrypoint.sh
