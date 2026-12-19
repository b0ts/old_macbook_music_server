# 1. Access the NAS and verify the music copies

> Current status (December 19, 2026): Initial NAS backups are complete per the user. The comparison procedures below are historical proposals, not current instructions. Do not repeat setup or checksum tests. Nightly automation is installed and its automatic 02:00 run succeeded for both shares after bash Full Disk Access was enabled; see the [nightly NAS backup how-to](../reference/nas_nightly_backup_installation.md).

## Goal and why we chose this setup

Public provides a common playback folder for Plex and Sonos. The original WD user share preserves the earlier collection.

## Three-volume backup layout on the i7

The Intel i7's internal APFS container was divided into three separately named volumes so the Plex server, NAS backup, and Home Assistant backup have clear storage boundaries. Create or verify this layout before installing any backup job. Use Disk Utility or `diskutil` only after confirming the intended APFS container and the available free space; never repartition a disk that contains the live Plex library or an existing backup.

| Volume | Approximate size | Purpose | Mount point |
|---|---:|---|---|
| `MusicServerBackup` | 90.6 GB | Reserved backup space for the Plex music server and its local server data | `/Volumes/MusicServerBackup` |
| `NASBackup` | 1.5 TB | Nightly backup destination for the NAS `Public` and `oem` shares | `/Volumes/NASBackup` |
| `XubuntuBackup` | 500 GB | Backup destination made available to the Xubuntu/Ubuntu Home Assistant laptop | `/Volumes/XubuntuBackup` |

The `NASBackup` volume is used by the `plex` account's 02:00 LaunchAgent. The `XubuntuBackup` volume contains a `HomeAssistant` directory owned by `plex`; the Surface Pro sends its protected `/home/oem/homeassistant` archive there over SSH at 03:00. See the [NAS nightly backup how-to](../reference/nas_nightly_backup_installation.md) and the [Home Assistant backup how-to](https://github.com/b0ts/old_laptop_xubuntu_home_assistant_alarmo/blob/main/docs/components/12_home_assistant_backup.md) for the two jobs.

Keep the three volume names and mount points stable. The backup scripts intentionally stop when the expected volume is not mounted so a disconnected or substituted disk cannot silently become a backup destination.

### Creation sequence

1. Open **Disk Utility** on the i7 and choose **View > Show All Devices**.
2. Select the existing internal APFS container that has free space. Do not select the physical disk or a volume containing the live Plex library.
3. Add an APFS volume named `MusicServerBackup`, assigning about 90.6 GB for Plex server backup data.
4. Add an APFS volume named `NASBackup`, assigning about 1.5 TB for the NAS share backups.
5. Add an APFS volume named `XubuntuBackup`, assigning about 500 GB for the Xubuntu/Ubuntu Home Assistant backup destination.
6. Apply the changes, confirm that all three volumes mount under `/Volumes/`, and record their names and sizes.
7. Create `/Volumes/XubuntuBackup/HomeAssistant`, make it writable by the i7 `plex` account, and verify that the Surface Pro can write through its dedicated backup SSH key.
8. Before enabling scheduled jobs, verify each destination by its exact name and mount point. The NAS installer checks the `NASBackup` volume identity; the Home Assistant job checks that `XubuntuBackup/HomeAssistant` is writable.

If the free space is not sufficient for these sizes, stop and redesign the allocation before creating any volume. Do not erase, delete or resize an existing volume as part of routine backup setup.

## Step 1 — Identify the shares

On the Intel Mac as plex, check Finder for Public and oem. Local network access was already enabled. Finder initially showed only Public. Using Connect As with the existing oem account exposed the original collection. If access is missing, check the saved connection before considering account changes.

| Intel Mac path | Purpose |
|---|---|
| /Volumes/oem/Music/ | Original NAS collection |
| /Users/plex/Documents/MusicCopy/ | Initial Finder backup, roughly 30.2 GB and 6,394 entries |
| /Users/plex/Documents/MusicWorking/ | Historical staging, about 1,481 audio files |
| /Users/plex/Music/MusicLibrary/ | Organized local copy |
| /Volumes/Public/MusicLibrary/ | Organized playback copy |

An earlier count of about 3,662 audio files covered the broader Music folder excluding Music/Music. None of these numbers establishes the current song count.

## Step 2 — Check the original backup

Run only on the Intel Mac. Confirm the account, SMB host and share, and that the destination is on the intended local disk. Stop if a path is absent, empty unexpectedly or mounted elsewhere.

```sh
whoami
mount | grep smbfs
df -h /Volumes/oem/Music /Users/plex/Documents/MusicCopy
ls -ld /Volumes/oem/Music/ /Users/plex/Documents/MusicCopy/
```

Compare original NAS contents on the left to the Mac backup on the right. Keep both trailing slashes. The dry run reads checksums and can take time.

```sh
rsync -avnc /Volumes/oem/Music/ /Users/plex/Documents/MusicCopy/
printf 'rsync exit %s\n' "$?"
```

Record the exit status, errors, missing files and differences under B01 in [results](../04_test_results.md). A zero exit alone does not prove equality. Review listed changes for metadata versus content. This direction does not identify destination-only files.

Finder reported roughly ten inaccessible items. Visible errors involved Windows artwork and desktop.ini. A reversed operation also left a possible nested MusicCopy on the NAS. Inspect that folder separately and retain it. For a narrower second pass only, use the [handoff’s exclusions](../reference/music_server_handoff.md#5-initial-backup-and-rsync-investigation). Record exclusions and leave unresolved files open.

## Step 3 — Protect the organized library

Confirm which copy receives edits. Inventory both organized roots by relative path and compare checksums without writing. Investigate renamed or retagged tracks before treating them as missing. Never mirror the original tree onto the reorganized one. Follow the [restore procedure](../06_operations_and_maintenance.md) before considering cleanup.
