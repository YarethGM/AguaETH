.PHONY: help install build test deploy clean

help:
	@echo "AquaPay Web3 - Make Commands"
	@echo ""
	@echo "  make install    - Install all dependencies"
	@echo "  make build      - Build all components"
	@echo "  make test       - Run all tests"
	@echo "  make deploy     - Deploy contracts to testnets"
	@echo "  make dev        - Run development servers"
	@echo "  make clean      - Clean build artifacts"
	@echo ""

install:
	@echo "Installing dependencies..."
	cd frontend && npm install
	cd contracts && npm install
	cd backend && cargo fetch

build:
	@echo "Building project..."
	cd contracts && npm run compile
	cd backend && cargo build --release
	cd frontend && npm run build

test:
	@echo "Running tests..."
	cd contracts && npm run test
	cd backend && cargo test

deploy:
	@echo "Deploying contracts..."
	cd contracts && npm run deploy:scroll && npm run deploy:arbitrum

dev:
	@echo "Starting development servers..."
	npm run dev

clean:
	@echo "Cleaning build artifacts..."
	cd contracts && rm -rf artifacts cache typechain-types
	cd backend && cargo clean
	cd frontend && rm -rf .next out node_modules

