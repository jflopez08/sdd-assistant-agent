# Makefile — Standard Go QA targets template
#
# Minimum Make version: GNU Make 3.82 (ships with macOS Xcode CLT and Linux distros)
#   Check: make --version
#
# Required tools:
#   go              — Go toolchain (https://go.dev/dl/)
#   golangci-lint   — install: go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest
#                     or see: https://golangci-lint.run/usage/install/
#
# Usage:
#   make test       — run all tests with race detection
#   make lint       — run golangci-lint
#   make vet        — run go vet
#   make fmt        — format all Go source files in-place
#   make coverage   — generate and display an HTML coverage report
#   make all        — run fmt, vet, lint, and test in sequence

.DEFAULT_GOAL := all

# Adjust to override from the command line: make test GOFLAGS=-v
GOFLAGS   ?=
GOTEST    := go test $(GOFLAGS)
GOFMT     := gofmt -w
GOVET     := go vet
GOLINT    := golangci-lint run
COVFILE   := coverage.out
COVHTML   := coverage.html

# ──────────────────────────────────────────────────────────────────────────────
# test — run the full test suite with the race detector enabled
# ──────────────────────────────────────────────────────────────────────────────
.PHONY: test
test:
	$(GOTEST) -race -count=1 ./...

# ──────────────────────────────────────────────────────────────────────────────
# lint — run golangci-lint against the whole module
# ──────────────────────────────────────────────────────────────────────────────
.PHONY: lint
lint:
	$(GOLINT) ./...

# ──────────────────────────────────────────────────────────────────────────────
# vet — run go vet static analysis
# ──────────────────────────────────────────────────────────────────────────────
.PHONY: vet
vet:
	$(GOVET) ./...

# ──────────────────────────────────────────────────────────────────────────────
# fmt — format all .go files in-place with gofmt
# ──────────────────────────────────────────────────────────────────────────────
.PHONY: fmt
fmt:
	$(GOFMT) .

# ──────────────────────────────────────────────────────────────────────────────
# coverage — generate coverage.out then open an HTML report
# ──────────────────────────────────────────────────────────────────────────────
.PHONY: coverage
coverage:
	$(GOTEST) -race -count=1 -coverprofile=$(COVFILE) -covermode=atomic ./...
	go tool cover -func=$(COVFILE)
	go tool cover -html=$(COVFILE) -o $(COVHTML)
	@echo "Coverage report written to $(COVHTML)"

# ──────────────────────────────────────────────────────────────────────────────
# all — run quality checks in the recommended order
# ──────────────────────────────────────────────────────────────────────────────
.PHONY: all
all: fmt vet lint test
