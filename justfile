# Sample for the planned moox workspace; does not scaffold the applications.
# Requires just >= 1.38. Recipes run from this file's directory.
# One command per line keeps failures visible on both Unix and Windows.
set shell := ["sh", "-eu", "-c"]
set windows-shell := ["cmd.exe", "/c"]

# Show available commands.
default:
    @just --list

# Check that the required developer tools are available.
tools:
    rustc --version
    cargo --version
    node --version
    pnpm --version
    just --version

# Install JS dependencies and fetch Rust dependencies (requires lockfiles).
setup: tools
    pnpm install --frozen-lockfile
    cargo fetch --locked

# Build the Rust server and all JS workspace packages/apps.
build: build-backend build-web

# Build the backend from its workspace member, including required crates.
[working-directory: 'apps/backend']
build-backend:
    cargo build --release --locked

# Build JS packages/apps in dependency order; each needs a build script.
build-web:
    pnpm -r run build

# Compile and run the backend directly, WITHOUT automatic reload.
# Use either this command OR Herd for the backend, never both.
[working-directory: 'apps/backend']
dev-backend:
    cargo run --locked

# Run the frontend dev server (separate terminal; not alongside Herd's server).
dev-frontend:
    pnpm --dir apps/frontend run dev

# Run the admin dev server (separate terminal; not alongside Herd's server).
dev-admin:
    pnpm --dir apps/admin run dev

# Check Rust and TypeScript without producing release builds.
check:
    cargo check --workspace --locked
    pnpm -r run typecheck

# Run Rust and JS tests. JS test scripts must finish, not enter watch mode.
test:
    cargo test --workspace --locked
    pnpm -r run test

# Check formatting and linting without changing files.
lint:
    cargo fmt --all -- --check
    cargo clippy --workspace --all-targets --locked -- -D warnings
    pnpm -r run lint

# Apply backend migrations to the database configured for this application.
[working-directory: 'apps/backend']
migrate:
    cargo run --locked -- migrate

# Register all three apps. Requires Herd and per-app herd.yml files.
herd-setup: herd-link-backend herd-link-frontend herd-link-admin

[private]
[working-directory: 'apps/backend']
herd-link-backend:
    herd link api.moox

[private]
[working-directory: 'apps/frontend']
herd-link-frontend:
    herd link moox

[private]
[working-directory: 'apps/admin']
herd-link-admin:
    herd link admin.moox

# Display Herd-managed development processes.
herd-status:
    herd processes --all
