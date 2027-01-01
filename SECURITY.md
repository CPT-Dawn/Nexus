# Security

Nexus handles Wi-Fi and VPN secrets and talks to NetworkManager for your user, so security reports matter.

## Supported versions

Only the latest 2.x release gets fixes.

## Reporting a vulnerability

Email **ping@cptdawn.dev** with "Nexus security" in the subject. Please don't open a public issue. Include the version (`nexus --version`), what an attacker can do, and the steps to reproduce.

You'll get an answer within a week. Once a fix ships, the release notes credit you unless you'd rather stay anonymous.

## What Nexus promises

- The Daemon never runs as root; NetworkManager's polkit rules decide what it may do ([docs/polkit.md](docs/polkit.md)).
- Its socket is created mode `0600` in a `0700` directory under `$XDG_RUNTIME_DIR`, and it refuses connections from other users.
- Secrets never travel in socket events and are never logged.
- No telemetry and no update checks.

## Checking a release

GitHub Actions makes the releases, and no maintainer signs them. What proves that a tarball is ours is GitHub's build attestation: it records the repository, the workflow and the branch that built the file. Check it with the [GitHub CLI](https://cli.github.com/):

```sh
gh attestation verify FILE --repo CPT-Dawn/Nexus \
  --signer-workflow CPT-Dawn/Nexus/.github/workflows/release.yml \
  --source-ref refs/heads/main
```

The attestation covers the tarballs on the release page, which `nexus-nm-bin` installs. The AUR package `nexus-nm` builds from GitHub's source archive of the tag, and its PKGBUILD pins that archive's checksum.

Versions 2.0.0 to 2.0.3, and any release a maintainer makes by hand, have a signed tag (`git verify-tag vX.Y.Z`). To check the tarballs of 2.0.1 to 2.0.3 or of a release made by hand, use `--source-ref refs/tags/vX.Y.Z`. Older tarballs have no attestation. An automatic release's tag isn't signed, and its message and release notes say so.
