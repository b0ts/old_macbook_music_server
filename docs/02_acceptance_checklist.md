# 2. Acceptance checklist

IDs assigned in p04. Pending items are proposed checks. See [results](04_test_results.md).

| ID | Check and expected behavior | Status |
|---|---|---|
| N01 | Resolve NAS and open both shares | Reported pass |
| P01 | Scan Public in Plex and play music | Reported pass |
| R01 | Restart Intel Mac and verify mount, service and audio | Reported pass |
| S01 | Index Public in Sonos and play locally | Reported pass |
| S02 | Ask Sonos to advance the queue | Reported pass |
| M01 | Play Plexamp on home Wi-Fi | Reported pass |
| M02 | Play Plexamp over cellular | Reported pass |
| M03 | Play Plexamp via CarPlay | Reported pass |
| T01 | Play from personal server on Roku Stick | Reported pass |
| R02 | Reopen Plex settings and confirm automatic trash cleanup is off | Pending |
| B01 | Compare original against Mac backup and account for every discrepancy | Pending |
| B02 | Restore an independent backup sample and verify checksums and playback | Pending |
| C01 | Rip, tag and play one complete album in Plex and Sonos | Pending |
| C02 | Verify a compilation stays together with individual credits in both indexes | Pending |
| B03 | Install nightly job as plex and validate configuration | Passed 2026-12-18 |
| B04 | Run installed job; both shares succeed and launchd exits 0 | Passed 2026-12-18 at 22:50 PST after user-enabled privacy access |

Initial NAS backups are complete per user confirmation. B01/B02 are historical verification proposals, outside this continuation; no checksum tests are authorized. See [live evidence](reference/nas_nightly_backup_installation.md).
