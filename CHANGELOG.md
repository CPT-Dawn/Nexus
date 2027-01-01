# Changelog

Notable changes to Nexus. Versions follow [Semantic Versioning](https://semver.org/); the socket API's compatibility rules are in [docs/ipc.md](docs/ipc.md#compatibility).

## [Unreleased]

## [2.0.5] - 2027-01-01

- Dependencies: serde_json 1.0.158, tokio 1.55.1.

## [2.0.4] - 2027-01-01

- Security: zbus moves to 6.12.0 (RUSTSEC-2026-0752: A deadlock can stop a D-Bus service from answering calls).
- Security: zgvariant moves to 2.1.0 (RUSTSEC-2026-0751: Untrusted data can use up memory, overflow the stack or cause a panic).
- Released automatically: nothing else changed since the last release.

## [2.0.3] - 2026-12-31

- Security: zbus moves to 6.11.1, so a single D-Bus message can no longer cut Nexus off from the bus or use up its memory (RUSTSEC-2026-0740).

## [2.0.2] - 2026-12-28

- Security: zbus moves to 6.9.0, so a D-Bus message with an unknown header field can no longer cut Nexus off from the bus (RUSTSEC-2026-0724).

## [2.0.1] - 2026-12-18

- Security: serde_json and curve25519-dalek move to releases without their open RustSec advisories (RUSTSEC-2026-0649, -0650, -0659 and -0620).
- Release tarballs carry a build provenance attestation, which `gh attestation verify` checks.
- Docs: a new README, the reference moved into [docs/](docs/README.md), a recorded demo and a logo.

## [2.0.0] - 2026-11-10

A from-scratch rewrite. Nexus is now an unprivileged user Daemon over NetworkManager with three front ends: the TUI, the CLI and a launcher menu.

- Wi-Fi: WPA2/WPA3, OWE, hidden Networks, Enterprise (802.1X) sign-in, QR sharing, access point details, several cards.
- Ethernet with 802.1X, told apart as Unplugged or Misconfigured.
- VPNs: WireGuard import, creation and QR sharing; plugin VPNs such as OpenVPN, with their prompts.
- Hotspot with a generated password and QR code; Bluetooth tethering.
- Profile edits (IP, DNS, MAC, metered, priority) under a NetworkManager checkpoint that rolls back unless you keep it; passwords optionally kept in your keyring.
- Trust: Untrusted Networks can bring up a VPN and go metered on join.
- Captive Portal detection and login, desktop notifications, and `nexus doctor`.
- `nexus status --waybar`, `nexus menu`, `--json` everywhere, one exit code per failure, and a documented JSON-lines socket API frozen at version 1.
- Seven themes and custom ones, event-driven effects with no CPU at idle, and fallbacks down to 16 colours and ASCII.

## [1.0.1] - 2026-03-22

- The log moved from `XDG_DATA_HOME` to `XDG_STATE_HOME` ([#1](https://github.com/CPT-Dawn/Nexus/pull/1)).

## [1.0.0] - 2026-03-18

- First release.

[Unreleased]: https://github.com/CPT-Dawn/Nexus/compare/v2.0.5...HEAD
[2.0.5]: https://github.com/CPT-Dawn/Nexus/compare/v2.0.4...v2.0.5
[2.0.4]: https://github.com/CPT-Dawn/Nexus/compare/v2.0.3...v2.0.4
[2.0.3]: https://github.com/CPT-Dawn/Nexus/compare/v2.0.2...v2.0.3
[2.0.2]: https://github.com/CPT-Dawn/Nexus/compare/v2.0.1...v2.0.2
[2.0.1]: https://github.com/CPT-Dawn/Nexus/compare/v2.0.0...v2.0.1
[2.0.0]: https://github.com/CPT-Dawn/Nexus/compare/v1.0.1...v2.0.0
[1.0.1]: https://github.com/CPT-Dawn/Nexus/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/CPT-Dawn/Nexus/releases/tag/v1.0.0
