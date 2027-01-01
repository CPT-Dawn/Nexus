# shellcheck shell=bash disable=SC2034
# What is particular to Nexus in an automatic or prepared release.
# Sourced by release_lib.sh.

APP=Nexus
SHIPPED_CRATE=crates/nexus/Cargo.toml
BUILD_WORKFLOW=release.yml
# The AUR packages a release updates. nexus-nm-git follows main by itself.
AUR_PACKAGES=(nexus-nm nexus-nm-bin)
# What bring_back.sh runs before it merges: every check that main requires.
REQUIRED_WORKFLOWS=(ci.yml bench.yml deny.yml)
VERSIONED_DOCS=()
# Changes to these never reach a package.
UNSHIPPED=(.github docs demo assets rig scripts '*.md' 'crates/*/tests' crates/nexus-testkit deny.toml)

release_subject() { echo "chore(release): v$1"; }

# The changelog section of an automatic release. FIXES holds one advisory per
# line: id, title, crate, old version, new version. Empty when undoing.
automatic_section() { # VERSION FIXES
  echo "## [$1] - $(date -u +%F)"
  echo
  if [ ! -s "$2" ]; then
    echo "- ${BAD:?} is withdrawn: this is ${GOOD:?} again."
    return
  fi
  awk -F'\t' '{ printf "- Security: %s moves to %s (%s: %s).\n", $3, $5, $1, $2 }' "$2"
  echo "- Released automatically: nothing else changed since the last release."
}

# The section of an ordinary release: what Unreleased says, else the updates.
prepared_section() { # VERSION UNRELEASED UPDATES
  echo "## [$1] - $(date -u +%F)"
  echo
  if [ -s "$2" ]; then
    cat "$2"
  elif [ -s "$3" ]; then
    echo "- Dependencies: $(cat "$3")."
  else
    echo "- A maintenance release: changes to the code only."
  fi
}

# Unreleased is compared with the newest version, which isn't NEW when main has
# a later one that waits for its release.
link_changelog() { # FILE NEW PREVIOUS
  local url=https://github.com/CPT-Dawn/Nexus/compare newest
  newest=$(sed -n 's|^\[Unreleased\]: .*/v\(.*\)\.\.\.HEAD$|\1|p' "$1")
  sed -i "s|^\[$3\]: .*|[$2]: $url/v$3...v$2\n&|" "$1"
  if older "$2" "$newest" && grep -qF "## [$newest]" "$1"; then return; fi
  sed -i "s|^\[Unreleased\]: .*|[Unreleased]: $url/v$2...HEAD|" "$1"
}

KEEP_UNRELEASED=yes

# What makes a release a major one besides a breaking commit: returns 0 for yes
# and 1 for no, and anything else stops the release. BASE is the last release,
# HEAD is main. Here it is another wire protocol version: docs/ipc.md bumps it
# only for a breaking change, and other programs speak it.
also_major() { # BASE
  local file=crates/nexus-ipc/src/lib.rs line='^pub const (PROTOCOL|SUPPORTED): ' old new
  old=$(git show "$1:$file" | grep -E "$line") || return 2
  new=$(git show "HEAD:$file" | grep -E "$line") || return 2
  [ "$old" != "$new" ]
}
