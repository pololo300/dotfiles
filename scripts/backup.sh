#!/usr/bin/env bash
# Encrypted backup of the few things on this laptop that can't be re-downloaded.
#
#   backup.sh /mnt/usb/backups           to a folder (USB disk...)
#   backup.sh user@host:/path/backups    to a server over ssh
#   backup.sh                            to the DEST saved in ~/.config/backup.conf
#   backup.sh --list                     show what would go in, and sizes
#
# Makes one file per run: laptop-YYYYmmdd-HHMMSS.tar.zst.gpg (keeps the newest $KEEP).
# You choose a passphrase. WITHOUT IT THE BACKUP CANNOT BE OPENED: keep it off this laptop.
#
# Restore:  gpg -d FILE | tar --zstd -x -C /some/empty/folder
#
# Not included: ~/Pictures and ~/Media (large), Downloads, installed programs.
set -euo pipefail

KEEP=5
CONF="$HOME/.config/backup.conf"      # optional: DEST=user@host:/path  KEEP=10  EXTRA=(more paths)
EXTRA=()
INCLUDE=(
  Documents
  PolVal                              # Obsidian vault
  Zotero
  code
  .ssh .gnupg .password-store .local/share/keyrings
  .config/gh .config/rofi .config/hypr .config/waybar .config/theme .config/nvim
  .zshrc .gitconfig .tmux.conf
  .local/share/bin
)
EXCLUDE=(node_modules .venv venv __pycache__ .mypy_cache .pytest_cache .ruff_cache .next .turbo target 'S.gpg-agent*' '*.sock')
# Zen browser: saved passwords and bookmark backups (small)
cd "$HOME"
for p in .zen/*/; do
  for f in logins.json key4.db bookmarkbackups; do [[ -e $p$f ]] && INCLUDE+=("$p$f"); done
done

die() { echo "backup: $*" >&2; exit 1; }
# shellcheck disable=SC1090
if [[ -r $CONF ]]; then . "$CONF"; fi
INCLUDE+=("${EXTRA[@]}" .config/backup.conf)

have=(); for i in "${INCLUDE[@]}"; do if [[ -e $i ]]; then have+=("$i"); else echo "note: $i not found, skipped"; fi; done
ex=(); for e in "${EXCLUDE[@]}"; do ex+=(--exclude="$e"); done

# files you cannot read would abort tar: skip them, but say so
unread=()
while IFS= read -r -d '' f; do unread+=("$f"); ex+=(--exclude="$f"); done \
  < <(find "${have[@]}" -type d \( -name node_modules -o -name .venv -o -name venv -o -name target \) -prune -o ! -type l ! -readable -print0 2>/dev/null || true)
warn_unread() { if ((${#unread[@]})); then echo "WARNING: NOT backed up, no read permission (fix: chmod u+r FILE):"; printf '  %s\n' "${unread[@]}"; fi; }

if [[ ${1:-} == --list ]]; then du -shc "${ex[@]}" -- "${have[@]}" 2>/dev/null || true; warn_unread; exit; fi
[[ ${1:-} != -* ]] || die "unknown option $1"
DEST=${1:-${DEST:-}}; DEST=${DEST%/}
[[ -n $DEST ]] || die "no destination. Try: backup.sh /mnt/usb/backups   or   backup.sh user@host:/path"

# --- destination: local folder or ssh -------------------------------------
if [[ $DEST == *:* ]]; then
  host=${DEST%%:*} dir=${DEST#*:}
  at_dest() { ssh -o ConnectTimeout=10 "$host" "$1"; }
else
  dir=$(realpath -m "$DEST")
  # a USB path with nothing mounted would silently fill the laptop's own disk
  if [[ $dir == /mnt/* || $dir == /run/media/* || $dir == /media/* ]]; then
    up=$dir; while [[ ! -e $up ]]; do up=$(dirname "$up"); done
    [[ $(findmnt -no TARGET --target "$up") != / ]] || die "$dir is not on a mounted disk"
  fi
  at_dest() { bash -c "$1"; }
fi
q=$(printf %q "$dir")
at_dest "mkdir -p $q && test -w $q" || die "cannot write to $DEST"

# --- passphrase ------------------------------------------------------------
if [[ -n ${BACKUP_PASSPHRASE_FILE:-} ]]; then pass=$(<"$BACKUP_PASSPHRASE_FILE")
else
  read -rsp "Backup passphrase: " pass; echo; read -rsp "Again: " again; echo
  [[ $pass == "$again" ]] || die "passphrases differ"
fi
[[ ${#pass} -ge 8 ]] || die "use at least 8 characters"
crypt() { gpg --batch --quiet --yes --pinentry-mode loopback --no-symkey-cache --passphrase-fd 3 "$@" 3<<<"$pass"; }

# --- write, read back, then keep ------------------------------------------
name=laptop-$(date +%Y%m%d-%H%M%S).tar.zst.gpg
trap 'at_dest "rm -f $q/$name.partial" || true' EXIT
echo "Backing up to $DEST/$name ..."
# tar exit 1 = a file changed while being read: fine for a live system
{ tar --zstd "${ex[@]}" --warning=no-file-ignored -cf - -- "${have[@]}" || [[ $? -eq 1 ]]; } \
  | crypt -c --cipher-algo AES256 --compress-algo none -o - \
  | at_dest "cat > $q/$name.partial"

echo "Checking it by reading it back ..."
n=$(at_dest "cat $q/$name.partial" | crypt -d | tar --zstd -tf - | wc -l)
[[ $n -gt 100 ]] || die "check failed: only $n files readable"
at_dest "mv $q/$name.partial $q/$name && sync"
trap - EXIT

# only ever deletes this script's own files
at_dest "cd $q && ls -1 | grep -E '^laptop-[0-9]{8}-[0-9]{6}\.tar\.zst\.gpg\$' | sort -r | tail -n +$((KEEP + 1)) | xargs -r rm --"
echo "Done: $n files, $(at_dest "du -h $q/$name | cut -f1")."
warn_unread
command -v notify-send >/dev/null && notify-send "Backup finished" "$name" || true
