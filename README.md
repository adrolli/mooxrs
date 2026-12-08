# moox Rust

## Sample status

This repository currently contains a sample `justfile` and setup documentation.
The Rust and React applications have not been scaffolded yet. Commands other
than `just` and `just tools` require the workspace described below to exist.
No application, dependency installation, or Herd configuration is created by
adding these two files.

## Prerequisites

- **Git** for cloning the repository.
- **Rust and Cargo**, installed through [rustup](https://rustup.rs/). Follow the
  repository's `rust-toolchain.toml` once provided. Native dependencies may also
  require a C/C++ toolchain: Xcode Command Line Tools on macOS, the MSVC build
  tools on Windows, or your Linux distribution's compiler packages.
- **Node.js and pnpm**. Use the versions declared by the workspace's Node
  version file, `engines`, and `packageManager` fields once provided.
- **just 1.38 or newer**, a separate command runner. With Rust installed, run:

  ```sh
  cargo install just --locked
  ```

  This installs `just` for your user, not as a project dependency. Ensure
  Cargo's binary directory is on `PATH`: `~/.cargo/bin` on macOS/Linux or
  `%USERPROFILE%\.cargo\bin` on Windows. The recipes use `sh` on Unix and
  `cmd.exe` on Windows; no Bash installation is required on Windows.
- **The services required by the enabled bundles**, such as PostgreSQL or
  Valkey. Connection details belong in each application's environment.
- **Optional: Laravel Herd**, with support for `app_server` configurations, for
  local `.test` domains and managed application processes. Herd is not required
  to build or run the applications directly.

## Expected workspace

```text
moox/
├── Cargo.toml                 # Members: crates/*/* and apps/backend
├── Cargo.lock
├── package.json               # Private workspace root; pins pnpm
├── pnpm-workspace.yaml        # Members: packages/*/* and apps/{frontend,admin}
├── pnpm-lock.yaml
├── justfile
├── apps/
│   ├── backend/               # Cargo.toml, .env.example, optional herd.yml
│   ├── frontend/              # package.json, .env.example, optional herd.yml
│   └── admin/                 # package.json, .env.example, optional herd.yml
├── crates/                    # Laravel Rust crates for moox
└── packages/                  # NPM packages for moox
```

JavaScript packages/apps should define `build`, `typecheck`, `lint`, and
non-watching `test` scripts where applicable. Recursive pnpm commands only run
scripts where they exist; they do not prove that every package has checks.
Declare local package dependencies using `workspace:` so pnpm can order builds.
The root `package.json` is private and is not included in recursive builds.
Keep database/service requirements explicit for integration tests.

## First installation

Once the applications and workspace manifests exist:

1. Clone the repository and enter its root directory.
2. Verify your tools and install dependencies:

   ```sh
   just setup
   ```

   This runs `pnpm install --frozen-lockfile` and `cargo fetch --locked`.
   It does not build the applications, create databases, or run migrations.
   Maintainers must generate and commit both lockfiles during initial
   scaffolding; a fresh clone should use those committed versions.

3. Copy each application's `.env.example` to `.env` **only if `.env` does not
   already exist**. Set database connections, application URLs, API endpoints,
   and authentication configuration. Generate the backend application key using
   the framework's setup instructions. Never commit secrets; ignore `.env`
   files in Git. The sample `justfile` deliberately does not load a shared root
   `.env` into every application.
4. Start the required services and create the development database. Then run:

   ```sh
   just migrate
   ```

   This compiles/runs the backend and applies migrations to its configured
   database. It assumes the backend exposes Laravel Rust's `migrate` command.
5. Choose **one** development mode below.

### Development with Herd

Prepare an `apps/*/herd.yml` for each application, then run:

```sh
just herd-setup
just herd-status
```

The registration maps `api.moox.test` to the backend, `moox.test` to the
frontend, and `admin.moox.test` to the admin. Herd starts configured application
servers on demand. The setup recipe only links sites; it does not provision
services, apply `herd init`, or enable HTTPS.

Each app needs a suitable `app_server.command`. Servers must bind to
`127.0.0.1` and the port supplied by Herd (`PORT` or `{{port}}`). Configure the
React apps' allowed hosts and HMR for their Herd domains. Configure API URLs,
CORS, and authentication for the chosen origins. HTTPS setup is a separate step.
The React configurations must start their own Vite/TanStack Start servers;
they are not PHP applications. Check your installed Herd version's support.

Do not also run `just dev-backend`, `just dev-frontend`, or `just dev-admin`
for applications whose servers Herd already manages.

### Development without Herd

Run each command in its own terminal:

```sh
just dev-backend
just dev-frontend
just dev-admin
```

These are three separate, long-running processes. Configure distinct local
ports and matching API URLs in the applications. The React `dev` scripts
provide development reload behavior. The sample backend command uses plain
`cargo run`: stop and rerun it after Rust changes, or later configure an explicit
watch workflow. Stop each process with Ctrl+C.

## Build and verification

```sh
just check          # Rust compilation checks and package TypeScript checks
just lint           # Rust formatting, Clippy, and package lint scripts
just test           # Rust tests and package test scripts
just build          # Release backend plus all JS package/application builds
```

`just build-backend` and `just build-web` can also be run independently.
The backend build normally produces a binary under the workspace's
`target/release/` directory. The admin SPA produces static browser assets.
The TanStack Start frontend produces server and browser artifacts according
to its build configuration and needs its configured JavaScript server runtime
for SSR. A build does not deploy or start production services.

API code generation is intentionally not wired up yet: first define the
OpenAPI export command, schema location, and Orval configuration. Once those
exist, add an explicit codegen recipe before dependent TypeScript builds.

Run `just` to list the available recipes.

## References

- [just installation](https://just.systems/man/en/packages.html)
- [just recipe working directories](https://just.systems/man/en/working-directory.html)
- [Herd app-server configuration](https://herd.laravel.com/docs/macos/sites/herd-yaml#configuring-app-servers)
