# 4. Test results

## December 18, 2026 — Handoff review

Reported by the [prior project](reference/music_server_handoff.md), sections 1 and 5–8. No fresh device tests. Record new runs separately with date, device and evidence.

| ID | Observation | Outcome |
|---|---|---|
| N01 | Hostname resolved to 192.168.1.12 and both shares opened | Reported pass |
| P01 | NAS scan and playback worked | Reported pass |
| R01 | Public mounted, Plex started and music played | Reported pass |
| S01 | Local indexing and playback worked | Reported pass |
| S02 | Voice command advanced the song | Reported pass |
| M01 | iPhone playback worked | Reported pass |
| M02 | Remote cellular playback worked | Reported pass |
| M03 | CarPlay playback worked | Reported pass |
| T01 | Plex connected and played content | Reported pass |
| R02 | Current value unknown | Pending |
| B01 | Final comparison unavailable | Pending |
| B02 | No restore evidence | Pending |
| C01 | SuperDrive trial pending | Pending |
| C02 | Compilation trial pending | Pending |

## December 18, 2026 — Live nightly NAS backup installation

See the [installation and test evidence](reference/nas_nightly_backup_installation.md).

| ID | Observation | Outcome |
|---|---|---|
| B03 | SSH connected as plex to verified Intel i7; installer syntax, temporary version-retention probe, plist validation and launchd registration passed | Installation pass |
| B04 | Manually kicked registered job at 22:24:27 PST; both shares stopped at version-directory creation; TCC denied removable-volume access for bash; launchd exit 1 | Failed; privacy authorization and retest required |

The user confirms initial NAS backups are complete. Historical B01/B02 rows are not instructions to repeat setup or checksum tests. No NAS copy started in this test, no backup files were deleted, and Plex settings were unchanged.

Follow-up B04 retry at 22:28:58 PST on December 18: same version-directory permission failure for both shares; launchd runs 2, exit 1. No copy started. Local privacy authorization remains required.

## December 18, 2026 — Successful B04 retest after privacy authorization

User confirmed enabling Full Disk Access for `/bin/bash`. The installed launchd job ran from 22:32:14 to 22:50:35 PST. Public succeeded at 22:36:21 (12,930 entries, 0 files transferred); oem succeeded at 22:50:35 (45,554 entries, 10 files transferred, 481,078,953 bytes transferred file size). Both succeeded on attempt 1. Final log: `ALL NAS BACKUPS SUCCESSFUL`; launchd: not running, runs 3, last exit code 0. **B04 passed**, superseding the earlier failed attempts above.

The daily 02:00 schedule remains registered. Its automatic firing is not yet observed. No checksum or restore test was performed; no initial backup setup was repeated, backup files deleted or Plex settings changed. See [full evidence](reference/nas_nightly_backup_installation.md).
