# Contributing

Thanks for helping. Bug reports, ideas and pull requests are all welcome; for anything bigger than a fix, open an issue first so we can agree on the shape.

## Setup

Needs Rust 1.95 or newer and `dbus-daemon` (the tests run a private one). `socat` and `systemd-socket-activate` are optional: the tests that need them skip with a message.

```sh
git clone https://github.com/CPT-Dawn/Nexus && cd Nexus
cargo build
cargo test --workspace
```

## The checks CI runs

Run these before you push; CI fails on any of them.

```sh
cargo fmt --all --check
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test --workspace --locked
shellcheck scripts/nexus-switch.sh scripts/test-nexus-switch.sh
scripts/test-nexus-switch.sh
cargo deny check
```

The performance budgets run in their own workflow (`bench.yml`) on every change to `crates/`: the Daemon under 15 MB of memory, the TUI's first frame under 50 ms, and no CPU at idle. To measure them locally:

```sh
cargo test --release -p nexus --test s3_budgets -- --ignored --test-threads=1 --nocapture
```

[docs/testing.md](docs/testing.md) explains every test seam: the fake NetworkManager, the TUI on a pty, the real-hardware rig and the budgets.

## Running Nexus without touching your network

The `demo` example starts a private world: a private D-Bus, a scripted fake NetworkManager and a real Daemon, all in a temp dir. Nothing on your machine changes.

```sh
cargo build -p nexus
cargo run -p nexus-testkit --example demo -- target/debug/nexus wifi
```

Scenarios include `online`, `offline`, `portal`, `wifi`, `wifi-enterprise`, `radios`, `vpn`, `ethernet`, `hotspot`, `tether`, `profile`, `settings`, `effects` and `busy`. The comment at the top of [`crates/nexus-testkit/examples/demo.rs`](crates/nexus-testkit/examples/demo.rs) says what each one shows and which keys to try.

## Words and decisions

The UI, the code and the docs share one vocabulary: [GLOSSARY.md](GLOSSARY.md) lists each term and the words to avoid. The decisions behind the design are in [docs/adr/](docs/adr). The socket API is frozen at version 1 (ADR-0006): a new op, event or error code needs its documented example in [docs/ipc.md](docs/ipc.md) in the same change, and the conformance test runs it.

## Pull requests

- Branch from `main`, one logical change per PR.
- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/) (`fix(tui): …`, `feat(daemon): …`).
- A user-facing change updates the docs page it touches.

## Re-recording the demo

The README's GIF is recorded with [VHS](https://github.com/charmbracelet/vhs) from [`demo/nexus.tape`](demo/nexus.tape), against the demo world above:

```sh
cargo build --release -p nexus
cargo build --release -p nexus-testkit --example demo
vhs demo/nexus.tape
ffmpeg -i assets/demo.mp4 -vf "fps=25,scale='min(2560,iw)':-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=256:stats_mode=diff[p];[b][p]paletteuse=dither=none:diff_mode=rectangle" -loop 0 assets/demo.gif
```

## Releases

A maintainer tags `v2.x.y` with a signed tag. [`.github/workflows/release.yml`](.github/workflows/release.yml) builds the x86_64 and aarch64 tarballs, installs and starts both packages on a clean Arch system, then publishes the GitHub Release and updates the `nexus-nm` and `nexus-nm-bin` AUR packages.

[`release-pr.yml`](.github/workflows/release-pr.yml) keeps a pull request open with the next version and its [CHANGELOG.md](CHANGELOG.md) entry. To release, merge it and push the tag as it says. What you write under Unreleased becomes the entry.

### Automatic security releases

[`security-release.yml`](.github/workflows/security-release.yml) releases a security fix without waiting for a maintainer. It runs after every audit of `main`, daily at least:

1. It audits the last release, as shipped. Only RustSec vulnerabilities in crates the packages contain count, and `deny.toml` can ignore one with a reason.
2. If `main` already has the fixed versions, it takes the last release, changes those crates in `Cargo.lock` to what `main` uses, and bumps the patch version. Nothing else that is unreleased on `main` goes into the packages. The commit does take `main`'s workflow files: GitHub won't let a workflow push older ones.
3. That exact commit has to pass the tests, and its packages have to install and start on a clean Arch system.
4. Then it tags the commit, publishes it like any other release, merges the tag back into `main`, and opens an issue that says what shipped.

It stands back and opens an issue when the fix needs more than `Cargo.lock`, when `main` holds a version that isn't tagged yet, or after three automatic releases in a week.

```sh
gh workflow disable security-release.yml                     # stop it (enable turns it back on)
gh workflow run security-release.yml -f undo=v2.0.3          # ship that version again as the newest
```

An undo also pauses automatic releases until the next signed one. Pin or ignore the bad update on `main` before that.

The `nexus-nm-git` AUR package follows main on its own. Run [`.github/workflows/aur-git.yml`](.github/workflows/aur-git.yml) by hand (with `publish` ticked) once to create it, and again whenever `packaging/aur/nexus-nm-git/PKGBUILD` changes.
