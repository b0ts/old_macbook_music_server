# 2. Run Plex on the Intel MacBook

## What you need

Use the Intel server’s plex session. The following diagnostics are for a future inspection. Compare the results with the recorded setup.

```sh
whoami
sw_vers
dns-sd -G v4 MyCloud-1CSE0Y.local
```

Stop dns-sd with Control-C after resolution. The previous address was 192.168.1.12. Confirm the current address before relying on it.

```sh
mount | grep smbfs
smbutil statshares -a
ls -ld /Volumes/Public/MusicLibrary /Users/plex/Music/MusicLibrary
cat /etc/nsmb.conf
pgrep -fl 'Plex Media Server'
```

## Step 1 — Check SMB access

The earlier session negotiated SMB 3.1.1 and reported AES-128-CCM/GCM capabilities. Finder could read ABBA tracks even when Plex showed an empty library. The working /etc/nsmb.conf contained these settings together.

```ini
[default]
dir_cache_off=yes
mc_on=no
```

Plex scanned successfully after the changes and restart. Neither option was isolated. Preserve other configuration and avoid rewriting this file during routine checks.

## Step 2 — Check the library

For a rebuild, install Plex Media Server for macOS on the Intel Mac and open its administration interface in Chrome as the server owner. On the existing server, inspect the consolidated music library’s folders. Record the display name and complete source list. The reported playback tree is /Volumes/Public/MusicLibrary. Avoid adding the local copy as a second source.

Check [outage protection](../06_operations_and_maintenance.md) and confirm a known track opens from Public before scanning. Review scan completion in `~/Library/Logs/Plex Media Server/Plex Media Server.log` and play a known album. Keep raw logs private. Verify [clients](03_playback.md) after a configuration change.
