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

Releases go out by themselves. [`security-release.yml`](.github/workflows/security-release.yml) runs after every audit of `main`, daily at least, and releases the first of these that applies:

| What | When | What is in it |
| --- | --- | --- |
| The last release has a known vulnerability, and `main` has the fix | The same day | The last release with only the vulnerable crates updated |
| The last release is tagged, but GitHub or the AUR doesn't have it | In the next run | The same commit again |
| `main` has a version that isn't tagged | At once. The owner merged the release pull request | `main` as it is |
| Something else that ships has changed | Once the last release is a week old | All of `main` |

Ordinary changes wait for a week so that AUR users get one update with all of them instead of one per merge. Changes to CI, docs, tests and dev-dependencies never cause a release. `UNSHIPPED` in [`release_config.sh`](.github/scripts/release_config.sh) lists those paths.

Every release goes through the same steps, one release at a time:

1. The release is one commit with the new version and its [CHANGELOG.md](CHANGELOG.md) section. What you write under Unreleased becomes the section.
2. That exact commit has to pass the tests, the budgets and the run against a real NetworkManager, and its packages have to install and start on a clean Arch system. If one of these fails, nothing is published and an issue asks for the owner. The next daily run tries again.
3. Then [`release.yml`](.github/workflows/release.yml) tags the commit, publishes the tarballs with a build attestation, and updates the `nexus-nm` and `nexus-nm-bin` AUR packages.
4. [`bring_back.sh`](.github/scripts/bring_back.sh) merges the tag into `main`.

When a run dies between two of these steps, the next one picks up there.

The version follows the commits since the last release: a breaking change (`feat!:` or a `BREAKING CHANGE:` footer) makes it a major one, a `feat:` a minor one, anything else a patch. Another version of the [wire protocol](docs/ipc.md#compatibility) is a breaking change too, whatever the commit says.

### The release pull request

[`release-pr.yml`](.github/workflows/release-pr.yml) keeps a pull request open that shows the next ordinary release. Nobody has to merge it. Merging it releases that version the same day. If a security release or an undo takes that version number first, the pull request is opened again with the next one.

A major version goes out only that way. An issue assigned to the owner links the pull request, and merging it is the whole approval. Until then security fixes still go out, and everything else waits.

### Security fixes

Only RustSec vulnerabilities in crates the packages contain count, and `deny.toml` can ignore one with a reason. The release takes the last one, changes those crates in `Cargo.lock` to what `main` uses, and bumps the patch version. The commit also takes `main`'s workflow files, because GitHub won't let a workflow push older ones. When the fix needs more than `Cargo.lock`, all of `main` is released that day instead. Each crate that can be fixed is, whatever the others need, and the release notes name what stays open.

### When it stops

An issue named "A release needs you" says why and what to do, and closes once the last release is on GitHub and in the AUR. It opens when a release fails, after three automatic releases in a week, when `main`'s dependencies have a vulnerability the last release doesn't, or when someone changed the release pull request by hand.

```sh
gh workflow disable security-release.yml                     # stop every automatic release (enable turns it back on)
gh workflow run security-release.yml -f undo=v2.0.3          # ship that version again as the newest
gh workflow run security-release.yml -f now=true             # release main without waiting for the week to end
gh workflow run security-release.yml -f now=true -f dry_run=true   # build, test and install it, publish nothing
```

When an undo fails before it has published anything, an issue named "An undo needs you" says so. Nothing tries an undo again by itself and nothing closes that issue, so run the command again and close it.

An undo also pauses automatic releases, security fixes included, until the release pull request is merged after it. Revert or pin what was bad on `main` before that.

### By hand

Disable `security-release.yml` first, or it releases the new version as soon as `main` has it. Then bump `version` in the root `Cargo.toml`, run `cargo update --workspace`, turn the Unreleased section into `## [X.Y.Z] - <date>` with its links at the bottom, and commit `chore(release): vX.Y.Z`. When CI is green:

```sh
git tag -s vX.Y.Z -m "Nexus X.Y.Z"
git push origin vX.Y.Z
```

The tag starts `release.yml`. Enable `security-release.yml` again once the release is out.

The `nexus-nm-git` AUR package follows main on its own. Run [`.github/workflows/aur-git.yml`](.github/workflows/aur-git.yml) by hand (with `publish` ticked) once to create it, and again whenever `packaging/aur/nexus-nm-git/PKGBUILD` changes.
