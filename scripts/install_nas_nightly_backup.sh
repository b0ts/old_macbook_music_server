#!/bin/bash
# Install for the i7 Plex MacBook only (macOS Sequoia, account plex).
# Run with: /bin/bash ~/Downloads/install_nas_nightly_backup.sh
set -eu
set -o pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export LC_ALL=C

LABEL=com.local.nas-nightly-backup
BASE="$HOME/Library/Application Support/NASBackup"
SCRIPT="$BASE/nas-backup.sh"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG="$HOME/Library/Logs/NASBackup.log"
DOMAIN="gui/$(id -u)"
DEST=/Volumes/NASBackup
UUID=AFE0433A-5B97-42FD-B372-D032A28BB409

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

[[ "$(uname -s)" == Darwin ]] || die "This installer must run on the i7 Mac."
[[ "$(id -un)" == plex && "$HOME" == /Users/plex ]] || die "Log in to the i7 as plex. Do not run with sudo."

info="$(diskutil info "$DEST" 2>/dev/null)" || die "NASBackup is not mounted."
printf '%s\n' "$info" | awk -v uuid="$UUID" '
    $1=="Mount" && $2=="Point:" && $3=="/Volumes/NASBackup" {mountok=1}
    $1=="Volume" && $2=="UUID:" && $3==uuid {uuidok=1}
    END {exit !(mountok && uuidok)}
' || die "NASBackup mount point or Volume UUID did not match."
[[ -d "$DEST/Public" && -d "$DEST/oem" ]] || die "Expected existing Public and oem backups are missing."
[[ ! -L "$DEST/Public" && ! -L "$DEST/oem" ]] || die "An expected backup directory is a symbolic link."
[[ ! -e "$SCRIPT" && ! -e "$PLIST" ]] || die "Backup script or LaunchAgent already exists; nothing was overwritten."
if launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; then
    die "A job with this label is already registered."
fi

# Test version retention with two tiny local files, never with live NAS files.
probe="$(mktemp -d "${TMPDIR:-/tmp}/nas-backup-probe.XXXXXXXX")"
trap 'if [[ -n "${probe:-}" && -d "$probe" ]]; then /bin/rm -rf -- "$probe"; fi' EXIT
mkdir -p "$probe/source" "$probe/destination" "$probe/versions"
printf 'old\n' > "$probe/destination/probe.txt"
printf 'new content\n' > "$probe/source/probe.txt"
printf 'old\n' > "$probe/expected-old.txt"
printf 'new content\n' > "$probe/expected-new.txt"
/usr/bin/rsync -ab --backup-dir="$probe/versions" "$probe/source/" "$probe/destination/" || die "rsync version-retention test failed."
cmp -s "$probe/versions/probe.txt" "$probe/expected-old.txt" || die "rsync did not preserve the old file."
cmp -s "$probe/destination/probe.txt" "$probe/expected-new.txt" || die "rsync did not transfer the new file."
printf 'PASS: rsync preserved the previous version in a local test.\n'

mkdir -p "$BASE" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
cat > "$SCRIPT" <<'BACKUP_SCRIPT'
#!/bin/bash
# Nightly incremental backups of the two WD My Cloud Home SMB shares.
# Use launchctl kickstart for a manual run; launchd prevents job overlap.
set -u
set -o pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export LC_ALL=C

DEST=/Volumes/NASBackup
UUID=AFE0433A-5B97-42FD-B372-D032A28BB409
HOST=MyCloud-1CSE0Y.local
RUN_ID="$(date '+%Y-%m-%d_%H%M%S')-$$"

log() {
    printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')" "$*"
}

destination_ok() {
    local info
    info="$(diskutil info "$DEST" 2>/dev/null)" || return 1
    printf '%s\n' "$info" | awk -v uuid="$UUID" '
        $1=="Mount" && $2=="Point:" && $3=="/Volumes/NASBackup" {mountok=1}
        $1=="Volume" && $2=="UUID:" && $3==uuid {uuidok=1}
        END {exit !(mountok && uuidok)}
    '
}

share_ok() {
    local share="$1"
    /sbin/mount | awk -v sh="$share" '
        $2=="on" && $3=="/Volumes/" sh && $4~/^\(smbfs,/ {
            src=tolower($1)
            if (src=="//oem@mycloud-1cse0y.local/" tolower(sh) ||
                src=="//oem@mycloud-1cse0y._smb._tcp.local/" tolower(sh)) ok=1
        }
        END {exit !ok}
    '
}

mountpoint_occupied() {
    /sbin/mount | awk -v mp="/Volumes/$1" '
        $2=="on" && $3==mp {found=1}
        END {exit !found}
    '
}

ensure_share() {
    local share="$1" i
    if share_ok "$share"; then return 0; fi
    if mountpoint_occupied "$share"; then
        log "ERROR: /Volumes/$share is mounted from an unexpected source; refusing to proceed."
        return 1
    fi
    log "Attempting to reconnect $share using Finder and saved Keychain credentials."
    /usr/bin/open -g "smb://oem@$HOST/$share" || return 1
    for ((i=0; i<12; i++)); do
        sleep 5
        if share_ok "$share"; then
            log "Reconnected $share."
            return 0
        fi
    done
    log "ERROR: could not verify the expected $share mount; no copy attempted."
    return 1
}

backup_share() {
    local share="$1" attempt rc versions
    for attempt in 1 2; do
        if ! destination_ok; then
            log "ERROR: expected NASBackup volume is not mounted; aborting $share."
            return 1
        fi
        if [[ ! -d "$share" || -L "$share" || -L _Versions ]]; then
            log "ERROR: expected destination directory missing or is a symlink; refusing to write."
            return 1
        fi
        if ensure_share "$share"; then
            # Hold working directory on the verified external file system.
            # Use a unique version directory for each attempt.
            versions="$DEST/_Versions/$RUN_ID/$share/attempt-$attempt"
            if ! destination_ok; then
                log "ERROR: destination disappeared before the transfer."
                return 1
            fi
            if ! mkdir -p "$versions"; then
                log "ERROR: could not create version directory for $share."
                return 1
            fi
            log "Starting $share (attempt $attempt)."
            /usr/bin/rsync -ab --backup-dir="$versions" --stats --timeout=1200 \
                "/Volumes/$share/" "$share/"
            rc=$?
            if [[ "$rc" == 0 ]] && destination_ok && share_ok "$share"; then
                log "SUCCESS: $share (rsync exit 0)."
                return 0
            fi
            log "WARNING: $share did not complete (rsync exit $rc or mount changed)."
        fi
        if [[ "$attempt" == 1 ]]; then
            log "Waiting 60 seconds before retry."
            sleep 60
        fi
    done
    log "ERROR: $share incomplete after two attempts."
    return 1
}

log "=== NAS backup started: $RUN_ID ==="
if ! destination_ok; then
    log "ERROR: NASBackup not mounted with expected UUID. No files copied."
    exit 1
fi
# Normal unmounting is prevented while this directory is in use; if storage
# forcibly disconnects, the copy fails instead of deliberately remounting it.
cd "$DEST" || exit 1
status=0
backup_share Public || status=1
backup_share oem || status=1
if [[ "$status" == 0 ]]; then
    log "=== ALL NAS BACKUPS SUCCESSFUL ==="
else
    log "=== NAS BACKUP INCOMPLETE; see errors above ==="
fi
exit "$status"
BACKUP_SCRIPT

chmod 700 "$SCRIPT"
cat > "$PLIST" <<'LAUNCH_PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.local.nas-nightly-backup</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>/Users/plex/Library/Application Support/NASBackup/nas-backup.sh</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>2</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>/Users/plex/Library/Logs/NASBackup.log</string>
    <key>StandardErrorPath</key>
    <string>/Users/plex/Library/Logs/NASBackup.log</string>
</dict>
</plist>
LAUNCH_PLIST
chmod 600 "$PLIST"
touch "$LOG"
chmod 600 "$LOG"
/bin/bash -n "$SCRIPT"
/usr/bin/plutil -lint "$PLIST"
launchctl bootstrap "$DOMAIN" "$PLIST"
launchctl print "$DOMAIN/$LABEL" >/dev/null

printf '\nInstalled %s: daily at 02:00 local time.\n' "$LABEL"
printf 'Nothing has been copied from the NAS yet by this installer.\n'
printf 'Trigger a real test using:\n  launchctl kickstart gui/%s/%s\n' "$(id -u)" "$LABEL"
printf 'View the log using:\n  tail -f "%s"\n' "$LOG"
