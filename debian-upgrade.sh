#!/bin/bash
set -euo pipefail

VERSION="1.0.7"
TARGET_VERSION="${TARGET_VERSION:-auto}"
umask 077

# ========= Defaults / Flags =========
AUTO_REBOOT=false
ASSUME_YES=false
KEEP_FOREIGN_PACKAGES=false
KEEP_EXTERNAL_REPOS=false
PRESERVE_NETWORK=true
DO_XRDP_FIX=false
DRY_RUN=false

export DEBIAN_FRONTEND=noninteractive

LANGUAGE="de"

# ========= Language Select =========
select_language() {
  if $ASSUME_YES || [[ ! -t 0 ]]; then return 0; fi
  echo "Please select your language / Bitte wählen Sie Ihre Sprache:"
  echo "1) English"
  echo "2) Deutsch"
  read -rp "Selection [1-2]: " LANG_CHOICE
  case "${LANG_CHOICE:-2}" in
    1) LANGUAGE="en" ;;
    *) LANGUAGE="de" ;;
  esac
}

set_language_strings() {
  if [ "$LANGUAGE" = "en" ]; then
    T_USAGE="Usage: $0 [options]"
    T_OPTIONS="Options:"
    T_AR="--auto-reboot                Automatically reboot after upgrade"
    T_AY="--assume-yes, --non-interactive  Accept package and source prompts (no automatic reboot)"
    T_KFP="--keep-foreign-packages      Keep foreign packages"
    T_KER="--keep-external-repos        Keep external repositories"
    T_NPN="--no-preserve-network        Do NOT preserve/restore network settings"
    T_SXF="--xrdp-fix                   Opt in to xrdp/KDE setup"
    T_DRY="--dry-run                    Do not modify system, only show actions"
    T_HELP="-h, --help                   Show this help"
    T_ERR="Error"
    T_START="Starting Debian upgrade script..."
    T_ALREADY="Another upgrade script is already running."
    T_ROOT="This script must be run as root."
    T_CHECK_FOREIGN="Checking for installed foreign packages..."
    T_FOREIGN_FOUND="Foreign packages found:"
    T_KEEPING_FOREIGN="Keeping foreign packages due to --keep-foreign-packages."
    T_REMOVE_FOREIGN_PROMPT="Remove foreign packages before the upgrade? [y/N]: "
    T_REMOVING_FOREIGN="Removing foreign packages..."
    T_NO_FOREIGN="No foreign packages found."
    T_CHECK_EXTERNAL="Checking for non-official Debian repositories..."
    T_EXTERNAL_FOUND="Non-official repositories found:"
    T_KEEPING_EXTERNAL="Keeping external repositories due to --keep-external-repos."
    T_DISABLE_EXTERNAL_PROMPT="Disable external repositories before the upgrade? [y/N]: "
    T_DISABLING_EXTERNAL="Disabling external repositories..."
    T_NO_EXTERNAL="No external repositories found."
    T_SPACE="Checking available disk space..."
    T_LOW_SPACE="Warning: Less than 5 GB of free space."
    T_SPACE_OK="Available space:"
    T_PENDING="Checking for pending configuration changes..."
    T_PENDING_FOUND="Pending configuration changes found:"
    T_NO_PENDING="No pending configuration changes found."
    T_CUR_VER="Current Debian codename:"
    T_TGT_VER="Target Debian codename:"
    T_ALREADY_UPTODATE="System already at target version."
    T_UPGRADE="System will be upgraded from"
    T_TO="to"
    T_CONN="Checking reachability of Debian servers..."
    T_CONN_OK="Debian servers reachable."
    T_TGT_INVALID="Invalid or unavailable Debian target."
    T_TGT_VALID="Valid Debian target."
    T_BKP_SOURCES="Backing up APT sources..."
    T_BKP_DONE="Backup completed at:"
    T_UPDATE_SYS="Updating current system and fixing package issues..."
    T_UPD_SOURCES="Updating package sources to"
    T_SOURCES_OK="Sources updated to"
    T_MIN_UPG="Performing minimal upgrade..."
    T_FULL_UPG="Performing full upgrade..."
    T_DONE="Upgrade complete. A reboot is required."
    T_PROMPT_REBOOT="Reboot now? [y/N]: "
    T_REBOOT="Rebooting..."
    T_REBOOT_LATER="Please reboot manually to finish."
    T_WARN="Warning"
    T_DISABLED="Disabled"
    T_NET_SNAPSHOT="Snapshotting current network state..."
    T_NET_WARN_STACK="Warning: Multiple network stacks detected. Ensure only one manages interfaces."
    T_NET_RESTORE="Restoring/ensuring network comes up after upgrade..."
    T_NET_UP="Brought interface up:"
    T_SSH_ENSURE="Ensuring OpenSSH server is installed/enabled..."
    T_XRDP_FIX="Applying optional xrdp/KDE fix..."
  else
    T_USAGE="Verwendung: $0 [Optionen]"
    T_OPTIONS="Optionen:"
    T_AR="--auto-reboot                Neustart nach dem Upgrade automatisch durchführen"
    T_AY="--assume-yes, --non-interactive  Paket- und Quellenfragen bestätigen (kein automatischer Neustart)"
    T_KFP="--keep-foreign-packages      Fremdpakete beibehalten"
    T_KER="--keep-external-repos        Externe Repositories beibehalten"
    T_NPN="--no-preserve-network        Netzwerk NICHT sichern/wiederherstellen"
    T_SXF="--xrdp-fix                   xrdp/KDE einrichten"
    T_DRY="--dry-run                    NUR anzeigen, nichts ändern"
    T_HELP="-h, --help                   Hilfe anzeigen"
    T_ERR="Fehler"
    T_START="Starte Debian Upgrade Skript..."
    T_ALREADY="Ein anderes Upgrade-Skript läuft bereits."
    T_ROOT="Dieses Skript muss als root ausgeführt werden."
    T_CHECK_FOREIGN="Prüfe installierte Fremdpakete..."
    T_FOREIGN_FOUND="Fremdpakete gefunden:"
    T_KEEPING_FOREIGN="Fremdpakete werden beibehalten (--keep-foreign-packages)."
    T_REMOVE_FOREIGN_PROMPT="Fremdpakete vor dem Upgrade entfernen? [j/N]: "
    T_REMOVING_FOREIGN="Entferne Fremdpakete..."
    T_NO_FOREIGN="Keine Fremdpakete gefunden."
    T_CHECK_EXTERNAL="Prüfe nicht-offizielle Debian-Repositories..."
    T_EXTERNAL_FOUND="Nicht-offizielle Repositories gefunden:"
    T_KEEPING_EXTERNAL="Externe Repositories werden beibehalten (--keep-external-repos)."
    T_DISABLE_EXTERNAL_PROMPT="Externe Repositories vor dem Upgrade deaktivieren? [j/N]: "
    T_DISABLING_EXTERNAL="Deaktiviere externe Repositories..."
    T_NO_EXTERNAL="Keine externen Repositories gefunden."
    T_SPACE="Prüfe verfügbaren Speicherplatz..."
    T_LOW_SPACE="Warnung: Weniger als 5 GB frei."
    T_SPACE_OK="Freier Speicher:"
    T_PENDING="Prüfe ausstehende Konfigurationsänderungen..."
    T_PENDING_FOUND="Ausstehende Konfigurationsänderungen gefunden:"
    T_NO_PENDING="Keine ausstehenden Konfigurationsänderungen."
    T_CUR_VER="Aktueller Debian-Codename:"
    T_TGT_VER="Ziel-Codename:"
    T_ALREADY_UPTODATE="System bereits auf Zielversion."
    T_UPGRADE="Upgrade von"
    T_TO="nach"
    T_CONN="Prüfe Erreichbarkeit der Debian-Server..."
    T_CONN_OK="Debian-Server erreichbar."
    T_TGT_INVALID="Ungültiges oder nicht verfügbares Debian-Ziel."
    T_TGT_VALID="Gültiges Debian-Ziel."
    T_BKP_SOURCES="Sichere APT-Quellen..."
    T_BKP_DONE="Backup abgelegt unter:"
    T_UPDATE_SYS="Aktualisiere System & behebe Paketfehler..."
    T_UPD_SOURCES="Setze Paketquellen auf"
    T_SOURCES_OK="Quellen aktualisiert auf"
    T_MIN_UPG="Führe Minimal-Upgrade durch..."
    T_FULL_UPG="Führe Voll-Upgrade durch..."
    T_DONE="Upgrade abgeschlossen. Neustart erforderlich."
    T_PROMPT_REBOOT="Jetzt neu starten? [j/N]: "
    T_REBOOT="Starte neu..."
    T_REBOOT_LATER="Bitte manuell neu starten."
    T_WARN="Warnung"
    T_DISABLED="Deaktiviert"
    T_NET_SNAPSHOT="Sichere aktuellen Netzwerkzustand..."
    T_NET_WARN_STACK="Warnung: Mehrere Netzwerk-Stacks erkannt. Sorge dafür, dass nur einer Interfaces verwaltet."
    T_NET_RESTORE="Stelle sicher, dass Netzwerk nach Upgrade wieder hochkommt..."
    T_NET_UP="Interface hochgefahren:"
    T_SSH_ENSURE="Stelle sicher, dass OpenSSH installiert/aktiv ist..."
    T_XRDP_FIX="Führe optionalen xrdp/KDE Fix aus..."
  fi
}

# ========= Args =========
while [[ $# -gt 0 ]]; do
  case "$1" in
    --auto-reboot) AUTO_REBOOT=true ;;
    --assume-yes|--non-interactive) ASSUME_YES=true ;;
    --keep-foreign-packages) KEEP_FOREIGN_PACKAGES=true ;;
    --keep-external-repos) KEEP_EXTERNAL_REPOS=true ;;
    --no-preserve-network) PRESERVE_NETWORK=false ;;
    --xrdp-fix) DO_XRDP_FIX=true ;;
    --skip-xrdp-fix) DO_XRDP_FIX=false ;;
    --dry-run) DRY_RUN=true ;;
    -h|--help)
      set_language_strings
      echo "Debian Upgrade $VERSION"; echo "$T_USAGE"; echo "$T_OPTIONS"
      echo "  $T_AR"; echo "  $T_AY"; echo "  $T_KFP"; echo "  $T_KER"
      echo "  $T_NPN"; echo "  $T_SXF"; echo "  $T_DRY"; echo "  $T_HELP"
      exit 0
      ;;
    *)
      echo "Unknown option: $1"; exit 1 ;;
  esac
  shift
done

select_language; set_language_strings

# ========= Root / Lock / Log =========
[ "$(id -u)" -eq 0 ] || { echo "$T_ROOT" >&2; exit 1; }

LOGFILE="/var/log/debian-upgrade.log"
log(){
  if $DRY_RUN; then printf '%s\n' "$*"
  else echo "[$(date '+%F %T')] $*" | tee -a "$LOGFILE"; fi
}
if ! $DRY_RUN; then
  exec 9>/run/lock/debian-upgrade.lock
  flock -n 9 || { log "$T_ALREADY"; exit 1; }
fi

run(){
  if $DRY_RUN; then log "[DRY] $*"; return 0; fi
  "$@"
}

ask_yn(){
  local prompt="$1" ans=""
  if $ASSUME_YES; then echo "y"; return; fi
  read -r -p "$prompt" ans || true
  if [[ "$ans" =~ ^[YyJj]$ ]]; then echo "y"; else echo "n"; fi
}

# Read both APT formats. Validate every active Debian suite before replacing
# any file. Keep disabled entries and third-party suites intact.
apt_sources() {
  python3 - /etc/apt "$CUR" "$TARGET" "$1" "$DRY_RUN" <<'PYAPT'
import os, re, sys, tempfile
from pathlib import Path
from urllib.parse import urlsplit

base, current, target, action, dry = sys.argv[1:]
base = Path(base)
paths = [base / 'sources.list']
if (base / 'sources.list.d').exists():
    paths.extend(sorted((base / 'sources.list.d').iterdir()))
changes = {}
main = False

def official(uri):
    host = urlsplit(uri).hostname or ''
    return host == 'debian.org' or host.endswith('.debian.org')

def suite(token, binary):
    global main
    name, separator, suffix = token.partition('-')
    if name not in (current, 'stable', 'oldstable'):
        sys.exit(f'Unexpected Debian suite {token} in {path}. Review sources first.')
    if binary and not separator:
        main = True
    if action == 'switch':
        return target + separator + suffix
    if action == 'prepare':
        return current + separator + suffix
    return token

def external(block):
    if action == 'check':
        print(path)
    if action == 'disable':
        return ''.join('# ' + line for line in block.splitlines(keepends=True))
    return block

def legacy(line):
    if not line.strip() or line.lstrip().startswith('#'):
        return line
    entry = re.match(r'^(\s*deb(?:-src)?\s+(?:\[[^\]]+\]\s+)?(\S+)\s+)(\S+)', line)
    if not entry:
        sys.exit(f'Invalid APT entry in {path}')
    if not official(entry[2]):
        return external(line)
    return entry[1] + suite(entry[3], line.split()[0] == 'deb') + line[entry.end():]

def stanza(block):
    lines = block.splitlines(keepends=True)
    fields = {}
    last = None
    for i, line in enumerate(lines):
        if line.startswith('#') or not line.strip():
            continue
        if line[0].isspace() and last:
            fields[last].append(i)
            continue
        key, sep, _ = line.partition(':')
        last = key.lower()
        if not sep or last in fields:
            sys.exit(f'Invalid field in {path}')
        fields[last] = [i]
    if not fields:
        return block
    def values(key):
        indexes = fields.get(key, [])
        return [v for j,i in enumerate(indexes)
                for v in (lines[i] if j else lines[i].partition(':')[2]).split()]
    if [v.lower() for v in values('enabled')] == ['no']:
        return block
    kinds = {official(uri) for uri in values('uris')}
    if len(kinds) != 1 or not values('suites') or not values('types'):
        sys.exit(f'Missing fields or mixed Debian and external URIs in {path}')
    if False in kinds:
        return external(block)
    for j, i in enumerate(fields['suites']):
        start = 0 if j else lines[i].index(':') + 1
        lines[i] = lines[i][:start] + re.sub(r'\S+', lambda m: suite(m[0], 'deb' in values('types')), lines[i][start:])
    return ''.join(lines)

for path in paths:
    if path.suffix not in ('.list', '.sources'):
        continue
    if path.is_symlink():
        sys.exit(f'Review symlinked APT source first: {path}')
    if path == base / 'sources.list' and not path.exists():
        continue
    old = path.read_text(encoding='utf-8')
    if path.suffix == '.list':
        new = ''.join(legacy(line) for line in old.splitlines(keepends=True))
    else:
        pieces = re.split(r'(\n[ \t]*\n)', old)
        new = ''.join(piece if n % 2 else stanza(piece) for n, piece in enumerate(pieces))
    if new != old:
        changes[path] = new
if not main:
    sys.exit('No supported active Debian base suite. Check your APT configuration.')
for path, text in changes.items():
    print(f'{action} {path}')
    if dry == 'true':
        continue
    st = path.stat()
    fd, tmp = tempfile.mkstemp(dir=path.parent)
    try:
        with os.fdopen(fd, 'w', encoding='utf-8') as out:
            out.write(text)
            os.fchown(fd, st.st_uid, st.st_gid)
            os.fchmod(fd, st.st_mode & 0o777)
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)
PYAPT
}

log "$T_START"
# shellcheck disable=SC1091
. /etc/os-release
[[ "${ID:-}" == debian && "${VERSION_ID:-}" =~ ^[0-9]+$ && -n "${VERSION_CODENAME:-}" ]] ||
  { log "$T_ERR: Debian required"; exit 1; }
CUR="$VERSION_CODENAME"
release="$TARGET_VERSION"
[[ "$release" != auto ]] || release=stable
[[ "$release" =~ ^[a-z]+$|^[0-9]+$ ]] || { log "$T_TGT_INVALID"; exit 1; }
log "$T_CONN"
metadata="$(curl -fsSL --proto '=https' --max-time 45 "https://deb.debian.org/debian/dists/$release/Release")" ||
  { log "$T_TGT_INVALID $release"; exit 1; }
TARGET="$(awk '/^Codename:/ {print $2}' <<< "$metadata")"
major="$(awk '/^Version:/ {split($2,v,"."); print v[1]}' <<< "$metadata")"
[[ "$TARGET" =~ ^[a-z]+$ && "$major" =~ ^[0-9]+$ ]] || { log "$T_TGT_INVALID $release"; exit 1; }
log "$T_CONN_OK"
log "$T_TGT_VALID $TARGET"
log "$T_CUR_VER $CUR"
log "$T_TGT_VER $TARGET"
if [[ "$CUR" == "$TARGET" ]]; then log "$T_ALREADY_UPTODATE"; exit 0; fi
(( major == VERSION_ID + 1 )) || { log "$T_ERR: $VERSION_ID -> $major. Upgrade one major release at a time."; exit 1; }
log "$T_UPGRADE $CUR $T_TO $TARGET."
log "$T_SPACE"
free_bytes="$(df --output=avail -B1 / | tail -1)"
if (( free_bytes < 5*1024*1024*1024 )); then log "$T_LOW_SPACE"; exit 1; fi
log "$T_SPACE_OK $((free_bytes/1024/1024)) MiB"
log "$T_CHECK_EXTERNAL"
EXT_REPOS="$(apt_sources check)"
disable_external=false
if [[ -n "$EXT_REPOS" ]]; then
  log "$T_EXTERNAL_FOUND"; log "$EXT_REPOS"
  if ! $KEEP_EXTERNAL_REPOS && [[ "$(ask_yn "$T_DISABLE_EXTERNAL_PROMPT")" == y ]]; then
    disable_external=true
  elif $KEEP_EXTERNAL_REPOS; then
    log "$T_KEEPING_EXTERNAL"
  fi
else
  log "$T_NO_EXTERNAL"
fi
# Never replace a live config with a package candidate without a manual review.
log "$T_PENDING"
pending="$(find /etc -type f \( -name '*.dpkg-new' -o -name '*.ucf-dist' \) -print)"
if [[ -n "$pending" ]]; then
  log "$T_PENDING_FOUND"; log "$pending"
  log "$T_WARN: Review these files before upgrading."
  $DRY_RUN || exit 1
else
  log "$T_NO_PENDING"
fi

NET_BKP_DIR="/root/upgrade-backup-$(date +%Y%m%d%H%M%S)-$$"
log "$T_BKP_SOURCES"
run mkdir -m 700 "$NET_BKP_DIR"
run cp -a /etc "$NET_BKP_DIR/etc"
run dpkg --audit
if ! $DRY_RUN; then log "$T_BKP_DONE $NET_BKP_DIR"; fi
ACTIVE_IFACE=""
if $PRESERVE_NETWORK; then
  log "$T_NET_SNAPSHOT"
  if systemctl is-active --quiet NetworkManager && systemctl is-active --quiet systemd-networkd; then
    log "$T_NET_WARN_STACK"
  fi
  ACTIVE_IFACE="$(ip -o -4 route show default 2>/dev/null | awk 'NR==1 {print $5}' || true)"
fi
if $disable_external; then
  log "$T_DISABLING_EXTERNAL"
  apt_sources disable
  if ! $DRY_RUN; then log "$T_DISABLED $EXT_REPOS"; fi
fi
apt_sources prepare

umask 022
log "$T_SSH_ENSURE"
run apt-get -o APT::Update::Error-Mode=any update
run apt-get install -y openssh-server
run systemctl enable --now ssh

# ========= Foreign packages =========
log "$T_CHECK_FOREIGN"
run apt-get install -y aptitude
FOREIGN=""
if command -v aptitude >/dev/null; then
  FOREIGN="$(aptitude search '~i!~ODebian' -F '%p' --disable-columns)"
elif ! $DRY_RUN; then
  exit 1
fi
if [ -n "$FOREIGN" ]; then
  log "$T_FOREIGN_FOUND"; log "$FOREIGN"
  if ! $KEEP_FOREIGN_PACKAGES; then
    if [ "$(ask_yn "$T_REMOVE_FOREIGN_PROMPT")" = "y" ]; then
      log "$T_REMOVING_FOREIGN"
      mapfile -t packages <<< "$FOREIGN"
      run apt-get remove --purge -y -- "${packages[@]}"
    else
      log "$T_WARN: foreign packages may impact the upgrade."
    fi
  else
    log "$T_KEEPING_FOREIGN"
  fi
else
  log "$T_NO_FOREIGN"
fi

# ========= Pre update fix =========
log "$T_UPDATE_SYS"
run apt-get -o APT::Update::Error-Mode=any update
run apt-get -o Dpkg::Options::="--force-confold" upgrade -y
run apt-get -o Dpkg::Options::="--force-confold" dist-upgrade -y
run apt-get --fix-broken install -y
run apt-get --purge autoremove -y
run apt-get autoclean -y

# Validate again after package updates, then switch enabled Debian entries only.
log "$T_UPD_SOURCES '$TARGET'..."
apt_sources switch
if ! $DRY_RUN; then log "$T_SOURCES_OK '$TARGET'."; fi

# ========= Upgrade =========
run apt-get -o APT::Update::Error-Mode=any update

log "$T_MIN_UPG"
run apt-get -o Dpkg::Options::="--force-confold" upgrade -y

log "$T_FULL_UPG"
run apt-get -o Dpkg::Options::="--force-confold" dist-upgrade -y

run apt-get --purge autoremove -y
run apt-get autoclean -y

# ========= Optional xrdp/KDE fix =========
if $DO_XRDP_FIX; then
  log "$T_XRDP_FIX"
  run apt-get install -y xrdp xorg dbus-x11 x11-xserver-utils
  if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != root ]] && command -v startplasma-x11 >/dev/null; then
    # Create a per-user session only as that user. Preserve existing settings.
    run runuser -u "$SUDO_USER" -- sh -c '
      if [ ! -e "$HOME/.xsession" ] && [ ! -L "$HOME/.xsession" ]; then
        set -C
        echo startplasma-x11 > "$HOME/.xsession"
      fi'
  fi
  run adduser xrdp ssl-cert
  run systemctl enable --now xrdp
fi

# ========= Network restore/ensure =========
if $PRESERVE_NETWORK; then
  log "$T_NET_RESTORE"
  # If active iface is empty or DOWN, try to bring the previous one back
  IFACE_NOW="$(ip -o -4 route show to default 2>/dev/null | awk '{print $5}' || true)"
  if [ -z "$IFACE_NOW" ] && [ -n "$ACTIVE_IFACE" ]; then
    run ip link set "$ACTIVE_IFACE" up || true
    # try DHCP first
    if command -v dhclient >/dev/null 2>&1; then run dhclient "$ACTIVE_IFACE" || true; fi
    log "$T_NET_UP $ACTIVE_IFACE"
  fi
  # If we had a static interfaces file before and it vanished, restore it
  if [ -f "$NET_BKP_DIR/etc/network/interfaces" ] && [ ! -f /etc/network/interfaces ]; then
    run cp -a "$NET_BKP_DIR/etc/network/interfaces" /etc/network/interfaces
    run systemctl restart networking || true
  fi
fi

# ========= Finish / Reboot =========
if ! $DRY_RUN; then log "$T_DONE"; fi
if $AUTO_REBOOT; then
  log "$T_REBOOT"; run reboot
else
  if ! $ASSUME_YES && [ "$(ask_yn "$T_PROMPT_REBOOT")" = "y" ]; then
    log "$T_REBOOT"; run reboot
  else
    log "$T_REBOOT_LATER"
  fi
fi
