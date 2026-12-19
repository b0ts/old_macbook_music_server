#!/bin/bash
set -euo pipefail

[[ "$(id -u)" == 0 ]] || { echo 'Run this installer with sudo.' >&2; exit 1; }

DEST=/Volumes/MusicServerBackup
PLIST=/Library/LaunchDaemons/com.local.plex-timemachine-daily.plist
[[ -d "$DEST" ]] || { echo "Missing Time Machine destination: $DEST" >&2; exit 1; }

INFO="$(/usr/sbin/diskutil info "$DEST")"
printf '%s\n' "$INFO" | /usr/bin/grep -q 'Volume Name:.*MusicServerBackup' || {
  echo "Mounted volume is not MusicServerBackup; refusing to change Time Machine." >&2
  exit 1
}
/usr/bin/tmutil destinationinfo | /usr/bin/grep -q 'Name[[:space:]]*: MusicServerBackup' || {
  echo 'MusicServerBackup is not the configured Time Machine destination.' >&2
  exit 1
}

/usr/bin/tmutil disable
/usr/bin/install -o root -g wheel -m 644 /tmp/com.local.plex-timemachine-daily.plist "$PLIST"
/bin/launchctl bootout system/com.local.plex-timemachine-daily 2>/dev/null || true
/bin/launchctl bootstrap system "$PLIST"
/bin/launchctl enable system/com.local.plex-timemachine-daily
/bin/launchctl print system/com.local.plex-timemachine-daily | /usr/bin/grep -E 'path =|state =|runs =|last exit code' || true
/usr/bin/tmutil destinationinfo
