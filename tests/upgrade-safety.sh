#!/usr/bin/env bash
# shellcheck disable=SC1090,SC2034,SC2317,SC2329
# Run only the parser, source editor and final decision with disposable files.
set -euo pipefail
script="$(cd "$(dirname "$0")"/.. && pwd)/debian-upgrade.sh"
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
cd "$work"
bash "$script" --non-interactive --help </dev/null > help
grep -q -- '--xrdp-fix' help
source <(sed -n '/^set_language_strings()/,/^}/p; /^ask_yn()/,/^}/p; /^apt_sources()/,/^}/p' "$script" |
    sed 's@python3 - /etc/apt@python3 - ./apt@')
LANGUAGE=en
set_language_strings
mkdir -p apt/sources.list.d
a=apt/sources.list
b=apt/sources.list.d/debian.sources
cat > "$a" <<'LIST'
deb [arch=amd64] https://deb.debian.org/debian bookworm main
deb https://security.debian.org/debian-security bookworm-security main
deb https://example.org/debian bookworm main
LIST
cat > "$b" <<'SOURCES'
Types: deb deb-src
URIs: https://deb.debian.org/debian
Suites: bookworm bookworm-updates
 bookworm-backports
Components: main

Types: deb
URIs: https://vendor.example.org/
Suites: stable
Components: main

Enabled: no
Types: deb
URIs: https://deb.debian.org/debian
Suites: testing
Components: main
SOURCES
CUR=bookworm TARGET=trixie DRY_RUN=true
[[ $(apt_sources check | wc -l) == 2 ]]
apt_sources switch
grep -q 'bookworm-security' "$a"
DRY_RUN=false
echo 'deb https://deb.debian.org/debian sid main' > apt/sources.list.d/unsupported.list
if apt_sources switch 2>/dev/null; then exit 1; fi
grep -q 'bookworm-security' "$a"
unlink apt/sources.list.d/unsupported.list
apt_sources disable
grep -q '^# deb https://example.org' "$a"
grep -q '^# URIs: https://vendor.example.org/' "$b"
apt_sources switch
grep -q '^deb .* trixie main$' "$a"
grep -q '^deb .* trixie-security main$' "$a"
grep -q 'example.org/debian bookworm main' "$a"
grep -q '^Suites: trixie trixie-updates$' "$b"
grep -q '^ trixie-backports$' "$b"
grep -q '^Suites: testing$' "$b"
CUR=trixie
[[ -z $(apt_sources check) ]]
ASSUME_YES=true AUTO_REBOOT=false
log(){ :; }
run(){ echo "$*" >> actions; }
source <(sed -n '/^# ========= Finish/,$p' "$script")
[[ ! -e actions ]]
AUTO_REBOOT=true
source <(sed -n '/^# ========= Finish/,$p' "$script")
[[ $(<actions) == reboot ]]
echo 'PASS startup, APT formats, mixed sources, dry-run, abort and reboot decisions'
