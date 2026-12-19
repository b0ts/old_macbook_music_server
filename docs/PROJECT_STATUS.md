# Project status and activity

## Current state

The [December 18 handoff](reference/music_server_handoff.md) reports working NAS playback through Plex and Sonos, including after a Mac restart. See [results](04_test_results.md) for individual checks. Initial NAS backups are complete per the user. Nightly automation is installed and its manually triggered launchd test passed for both shares after the user enabled bash Full Disk Access; see the [installation record](reference/nas_nightly_backup_installation.md). The SuperDrive workflow remains open.

The i7's APFS container has three dedicated volumes: `MusicServerBackup` for Plex music server backups, `NASBackup` for the NAS shares, and `XubuntuBackup` for the Xubuntu/Ubuntu Home Assistant machine. See [storage and the three-volume layout](components/01_storage.md).

Time Machine is configured on `MusicServerBackup` with a single 06:00 daily launchd-triggered backup. The manual launchd test passed with exit code 0 and a new backup at 06:32:29. See the [daily Time Machine how-to](reference/timemachine_daily_backup_installation.md).

CD-ripping staging is prepared on the i7 under `/Users/plex/Music/Rips/{Incoming,Tagged,Rejected}`. The first XLD test of Collie Buddz — *Take It Easy* produced 12 FLAC tracks, Picard organized the album with artwork, and the reviewed album was copied to the MyCloud-backed `/Volumes/Public/MusicLibrary`. After rebooting the i7 to clear a duplicate Plex process and scanning the existing Music library, Plex displayed the previous CDs and the new album. Playback of the first, middle and last tracks remains. See [CD ripping and Plex import](components/04_ripping.md).

## Next actions

1. On the Intel server, inspect Plex’s automatic trash setting before another scan. Record the current value and how Public mounts and Plex starts in [operations](06_operations_and_maintenance.md).
2. At the next routine check, follow the [nightly NAS backup how-to](reference/nas_nightly_backup_installation.md) to inspect the log for the automatic 02:00 run. Do not repeat initial setup or checksum tests.
3. Confirm the NAS address reservation and saved Sonos path. Fill in the outstanding [Plex settings](components/02_plex.md).
4. Run the [staged disc trial](components/04_ripping.md) before importing more albums.

## Activity

- December 17–18, 2026 — Earlier project reported successful [client tests](components/03_playback.md). Individual test dates were not preserved.
- December 18, 2026 — Reconciled p04 with the handoff from music_server_old, conversation “Rsync Music Comparison”. Documentation work only on Apple Silicon. No live Intel server, router or NAS checks.

- December 18, 2026, 22:24 PST — Verified SSH/i7 identity, installed nightly NAS LaunchAgent as plex without sudo and triggered it. Test failed before copying due to TCC denial for `/bin/bash`; exit 1. Installation and evidence recorded; successful execution pending user privacy authorization.

- December 18, 2026, 22:28 PST — Retried the installed job after continuation request; same macOS permission failure before copying, exit 1. Awaiting local privacy authorization on the i7.

- December 18, 2026, 22:50 PST — After user-enabled bash Full Disk Access, run `2026-12-18_223214-10099` succeeded for Public and oem on first attempts; launchd exit 0. Public transferred 0 files; oem transferred 10 files (481,078,953 bytes of reported file size). Daily 02:00 schedule remains registered.
- December 19, 2026 — Documented the i7 three-volume APFS layout: `MusicServerBackup` for Plex, `NASBackup` for the NAS shares, and `XubuntuBackup` for the Surface Pro Home Assistant backups.
- December 19, 2026 — Replaced Time Machine's hourly automatic starts with the daily 06:00 launchd job. Manual test passed with exit code 0; 61.58 MB copied to `MusicServerBackup`.
