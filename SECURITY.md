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

A maintainer's release has a signed tag (`git verify-tag`). A security fix to a dependency can be released automatically: its notes and its tag say so, the tag isn't signed, and it changes nothing in the packages but the fixed crates. Both kinds come from the same workflow, and its attestation tells them apart by the ref it ran on:

```sh
gh attestation verify FILE --repo CPT-Dawn/Nexus \
  --signer-workflow CPT-Dawn/Nexus/.github/workflows/release.yml \
  --source-ref refs/tags/vX.Y.Z        # signed release; refs/heads/main for an automatic one
```
