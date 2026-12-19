# Daily Time Machine backup for the Plex i7

This guide configures the Intel i7 Plex server to back up to the dedicated `MusicServerBackup` APFS volume once daily at **06:00 local time**. macOS normally starts Time Machine several times a day. A daily cadence is appropriate here because the NAS job runs at 02:00 and the Home Assistant job reaches the i7 at 03:00.

## Current storage layout

| Volume | Purpose | Mount point |
|---|---|---|
| `MusicServerBackup` | Time Machine backup of the i7 Plex server | `/Volumes/MusicServerBackup` |
| `NASBackup` | Nightly NAS share backup | `/Volumes/NASBackup` |
| `XubuntuBackup` | Surface Pro Home Assistant backup | `/Volumes/XubuntuBackup` |

The volume must remain mounted and the i7 must remain powered. Always check the exact volume name before starting a backup.

## Check the existing destination

```bash
tmutil destinationinfo
tmutil latestbackup
tmutil status
df -h /Volumes/MusicServerBackup
```

The destination should be `MusicServerBackup`, and `tmutil latestbackup` should return a completed backup path. Existing snapshots are retained when changing the schedule.

## Install the 06:00 schedule

Copy these files to `/tmp` on the i7:

- `scripts/install_timemachine_daily.sh`
- `scripts/com.local.plex-timemachine-daily.plist`

Run the installer as an administrator:

```bash
ssh -t plex-server 'sudo /tmp/install_timemachine_daily.sh'
```

The installer verifies the destination, disables macOS's hourly automatic starts, retains existing snapshots, and installs a root launchd job that runs `/usr/bin/tmutil startbackup --block` at 06:00 daily.

## Verify the schedule and first run

```bash
ssh plex-server 'sudo launchctl print system/com.local.plex-timemachine-daily'
ssh plex-server 'tmutil latestbackup; tmutil status; tail -80 /var/log/plex-timemachine-daily.log'
```

After 06:00, `tmutil status` should show `Running = 0` and `tmutil latestbackup` should show the new timestamp. If the volume is unavailable, reconnect it and run `sudo tmutil startbackup --block` after confirming the destination.

## Installation and test record

- Installed on the i7: 2026-12-19.
- Automatic hourly starts disabled: `AutoBackup = 0`.
- Daily launchd job: `com.local.plex-timemachine-daily`, scheduled for 06:00.
- Manual launchd test: passed; `runs = 1`, `last exit code = 0`.
- Test result: latest backup `2026-12-19-063229.backup`; 61.58 MB copied; Time Machine idle after completion.

## Operational limits

This is a local backup on the same external 4 TB disk as the other backup volumes. Keep the NAS and Home Assistant jobs separate, and do not delete Time Machine snapshots or change Plex's working configuration during routine checks.
