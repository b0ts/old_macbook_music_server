# 6. Operations and maintenance

## Operating record

### 1. Protect the Plex index

On the Intel Mac in Chrome, select the personal server’s Library settings. Inspect “Empty trash automatically after every scan” and record the value. If enabled, the recommendation is to turn it off, save and reopen settings to confirm. The current value is unknown. This protects index entries during outages. It does not back up audio files.

If Public disappears, defer scans and trash cleanup. Verify the NAS and mount, open a known file from Public and confirm the Plex source path before rescanning. Check Sonos separately. Avoid deleting or recreating a library to resolve a missing mount.

### 2. Confirm startup

Inspect the plex account’s Login Items, mounted shares and any existing startup scripts or agents. Record what mounts Public, what starts Plex and whether login is required. The earlier restart passed. At the next planned restart, verify the mount, server process and playback in that order. Avoid a disruptive outage simulation.

### 3. Verify and maintain backups

Initial NAS backups are complete per the user. Nightly incremental backup is installed for 02:00 local time as the plex GUI LaunchAgent, and the automatic trigger passed for both shares on December 19, 2026. Follow the [nightly NAS backup how-to](reference/nas_nightly_backup_installation.md) for installation, permission setup, manual testing and scheduled-run verification. Do not rerun the installer: it deliberately refuses to overwrite an existing installation. Keep plex logged in and the external backup drive connected.

Check the latest run in `~/Library/Logs/NASBackup.log` on the i7 for success on both shares and confirm launchd exit 0. Replaced files are retained under `/Volumes/NASBackup/_Versions`; neither versions nor logs are automatically pruned. No checksum tests, initial setup, backup deletion or Plex changes are authorized for this continuation. Restore testing remains a separate future task.

Time Machine is configured to use `/Volumes/MusicServerBackup`. The steady-state schedule is one daily backup at 06:00, after the 02:00 NAS and 03:00 Home Assistant jobs. The launchd job has passed a manual test with exit code 0. Follow the [daily Time Machine how-to](reference/timemachine_daily_backup_installation.md).

Use the [CD ripping and Plex import](components/04_ripping.md) workflow for new discs. Rip to private staging, review tags and playback, then publish one approved album to Public. Do not rip directly into the live Plex tree.

### 4. Check the network address

Match the WD device and active interface to the router’s DHCP lease and reservation list. Compare with the previously observed 192.168.1.12 and the saved Sonos folder. Record any mismatch before proposing a network change.

### 5. Add music

Use the [disc and tagging trial](components/04_ripping.md). For purchased tracks and recordings, start with an untouched original and a staging copy. Preserve original recording credits if no catalog entry matches.

## Maintenance log

| Date | Action | Result | Follow-up |
|---|---|---|---|
| 2026-12-18 | Reviewed historical evidence | Restart passed previously | Inspect trash setting and startup mechanism on Intel Mac |
| 2026-12-18 | Installed daily 02:00 NAS job as plex; user enabled bash Full Disk Access; monitored manual launchd test | Public and oem succeeded; exit 0 | Check a future automatic run in the log; keep plex logged in and NASBackup connected |
