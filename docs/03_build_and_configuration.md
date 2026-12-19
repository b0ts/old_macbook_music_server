# 3. Build and configuration

## Component records

| Component | Reported configuration |
|---|---|
| [Storage and migration](components/01_storage.md) | WD My Cloud Home, SMB 3.1.1, oem and Public shares |
| [Server](components/02_plex.md) | Intel Core i7 MacBook Pro, macOS Sequoia 15.8.4, plex account, Plex Media Server, Chrome |
| [Playback](components/03_playback.md) | Sonos local index and voice control, iPhone Plexamp, CarPlay and Roku Plex |
| [Disc preparation](components/04_ripping.md) | Picard installed, private i7 staging folders created, optical drive and secure ripper trial pending |
| Development | M5 MacBook Pro, 24 GB unified memory, separate from the always-on server |

## Installation and recovery checklist

Use this sequence for a future rebuild. On the working system, start with [operations](06_operations_and_maintenance.md). The checkmarks reflect the [handoff](reference/music_server_handoff.md).

- [x] Access the original user share, copy readable files to the Intel Mac and organize music under Public/MusicLibrary.
- [ ] Prove completeness of the backup before retiring any copy.
- [x] Mount Public on the Intel Mac, install Plex Media Server and scan the organized NAS tree.
- [x] Index the same folder directly in Sonos. Connect Plex clients to the personal server.
- [x] Verify automatic mounting, server startup and playback after restart.
- [ ] Capture the exact mount mechanism, server startup method, library roots, remote access mode and Sonos connection details before rebuilding.

## Proof-of-concept milestones

ABBA provided a local and NAS comparison during diagnosis. The combined SMB change and restart preceded a successful scan. [Test results](04_test_results.md) cover the two independent indexes. See the [exploration log](EXPLORATION_LOG.md) for unsuccessful approaches.

## Nightly NAS backup

Installed December 18, 2026 as plex: daily 02:00 LaunchAgent, incremental Public and oem copies to the UUID-checked external NASBackup volume, with retained replaced files. Installation and the final manually triggered launchd test passed. The initial privacy denial was resolved by the user enabling Full Disk Access for `/bin/bash`; both shares completed with exit 0 at 22:50:35 PST. See [installation, paths and test evidence](reference/nas_nightly_backup_installation.md). Initial backups are already complete per the user.
