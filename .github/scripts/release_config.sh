# shellcheck shell=bash disable=SC2034
# What is particular to Nexus in an automatic or prepared release.
# Sourced by release_lib.sh.

APP=Nexus
SHIPPED_CRATE=crates/nexus/Cargo.toml
BUILD_WORKFLOW=release.yml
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

# The section of a prepared release: what Unreleased says, else the updates.
prepared_section() { # VERSION UNRELEASED UPDATES
  echo "## [$1] - $(date -u +%F)"
  echo
  if [ -s "$2" ]; then cat "$2"; else echo "- Dependencies: $(cat "$3")."; fi
}

link_changelog() { # FILE NEW PREVIOUS
  local url=https://github.com/CPT-Dawn/Nexus/compare
  sed -i "s|^\[Unreleased\]: .*|[Unreleased]: $url/v$2...HEAD\n[$2]: $url/v$3...v$2|" "$1"
}

KEEP_UNRELEASED=yes

sign_steps() { # VERSION
  echo "git fetch origin"
  echo "git tag -s v$1 -m \"Nexus $1\" origin/main"
  echo "git push origin v$1"
}
