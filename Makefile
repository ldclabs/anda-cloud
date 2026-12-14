BUILD_ENV := rust

.PHONY: lint fix test test-runtime build-wasm build-did

lint:
	@cargo fmt
	@cargo fmt --manifest-path tests/canister_runtime/Cargo.toml
	@cargo clippy --all-targets --all-features
	@cargo clippy --manifest-path tests/canister_runtime/Cargo.toml --all-targets --all-features

fix:
	@cargo clippy --fix --workspace --tests

test:
	@AWS_LC_SYS_NO_ASM=1 cargo test --workspace --all-features -- --nocapture

test-runtime:
	@cargo test --locked --manifest-path tests/canister_runtime/Cargo.toml --test anda_registry_canister_test -- --ignored --nocapture

# cargo install ic-wasm
build-wasm:
	@cargo build --release --target wasm32-unknown-unknown --package anda_registry_canister
	@cargo build --release --target wasm32-unknown-unknown --package anda_x402_canister
# cargo install candid-extractor
build-did:
	candid-extractor target/wasm32-unknown-unknown/release/anda_registry_canister.wasm > rs/anda_registry_canister/anda_registry_canister.did
	candid-extractor target/wasm32-unknown-unknown/release/anda_x402_canister.wasm > rs/anda_x402_canister/anda_x402_canister.did
	dfx generate
