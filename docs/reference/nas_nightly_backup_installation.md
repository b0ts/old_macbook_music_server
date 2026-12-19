# Nightly NAS backup — installation and operation

This guide installs an unattended, incremental backup job on the Intel i7 Plex Mac. It backs up the existing `Public` and `oem` SMB shares to the already-established external `NASBackup` volume. It is intended for the existing system; it does not create the initial backups.

The job runs as the local `plex` account through a per-user LaunchAgent at 02:00 local time. Replaced destination files are retained under `_Versions`. The job does not delete source or destination files and does not use checksum comparison.

## Before you begin

Confirm the following on the i7:

1. Log in to the `plex` account. Do not use `sudo`.
2. Connect the external volume at `/Volumes/NASBackup`.
3. Mount the existing SMB shares at `/Volumes/Public` and `/Volumes/oem`.
4. Keep the Mac connected to AC power. On this installation, AC power has system sleep disabled; battery power may sleep.
5. If the lid will be closed, verify that the Mac remains reachable over SSH before relying on the overnight run. An external monitor is not required for this installation.
6. Confirm that the expected initial backup directories already exist:

   ```sh
   ls -ld /Volumes/NASBackup/Public /Volumes/NASBackup/oem
   ```

The expected backup volume has UUID `AFE0433A-5B97-42FD-B372-D032A28BB409`. The installer refuses a missing or mismatched volume, missing initial backup directories, symlinked backup directories, or an existing installation.

## Install the job

Run these commands from the M5:

```sh
scp ~/Downloads/install_nas_nightly_backup.sh \
  plex-server:/Users/plex/Downloads/install_nas_nightly_backup.sh

ssh plex-server \
  '/bin/bash -n /Users/plex/Downloads/install_nas_nightly_backup.sh && \
   /bin/bash /Users/plex/Downloads/install_nas_nightly_backup.sh'
```

The installer performs a small local `rsync` version-retention probe, validates the generated script and plist, creates the LaunchAgent, and registers the 02:00 schedule. The probe uses temporary files only; it does not read or modify the live NAS backup.

The installer creates:

```text
/Users/plex/Library/Application Support/NASBackup/nas-backup.sh
/Users/plex/Library/LaunchAgents/com.local.nas-nightly-backup.plist
/Users/plex/Library/Logs/NASBackup.log
```

Do not run the installer a second time. It intentionally refuses to overwrite an existing installation.

## Allow access to the external backup volume

macOS may deny a LaunchAgent’s `/bin/bash` process access to removable volumes. If a test run logs `Operation not permitted` while creating `/Volumes/NASBackup/_Versions`, grant access on the i7:

1. Open **System Settings → Privacy & Security → Full Disk Access**.
2. Unlock the settings.
3. Add `/bin/bash` using **+**, then **Command–Shift–G**.
4. Enter `/bin/bash`, choose **Open**, and enable its switch.

This is a local privacy authorization. Do not attempt to grant it through SSH.

## Verify the installation

Check the registered job and schedule:

```sh
ssh plex-server '\
  launchctl print gui/501/com.local.nas-nightly-backup | \
  grep -E "state =|runs =|last exit code|Hour|Minute"'
```

Expected schedule fields are `Hour => 2` and `Minute => 0`.

## Test the job manually

After Full Disk Access is enabled, trigger the registered job once:

```sh
ssh plex-server \
  'launchctl kickstart gui/501/com.local.nas-nightly-backup'
```

Monitor the log until the run finishes:

```sh
ssh plex-server \
  'tail -80 /Users/plex/Library/Logs/NASBackup.log; \
   launchctl print gui/501/com.local.nas-nightly-backup | \
   grep -E "state =|runs =|last exit code"'
```

Accept the test only when the new run contains:

```text
SUCCESS: Public (rsync exit 0).
SUCCESS: oem (rsync exit 0).
=== ALL NAS BACKUPS SUCCESSFUL ===
```

Launchd should then report `state = not running` and `last exit code = 0`.

## Verify the first automatic 02:00 run

Do not manually kick the job for this check. After 02:00, run:

```sh
ssh plex-server '\
  date; uptime; \
  ioreg -r -k AppleClamshellState -d 4 | grep AppleClamshellState; \
  tail -80 /Users/plex/Library/Logs/NASBackup.log; \
  launchctl print gui/501/com.local.nas-nightly-backup | \
  grep -E "state =|runs =|last exit code|Hour|Minute"'
```

Confirm that the log has a new `02:00:00` start, both share success lines, the `ALL NAS BACKUPS SUCCESSFUL` line, and launchd exit code 0. If the lid is closed, `AppleClamshellState = Yes` confirms that state during the check. A screen that turns off does not indicate that the Mac slept.

## Normal operation

Keep the i7 on AC power, keep `plex` logged in, leave the external `NASBackup` volume connected, and keep the NAS reachable. The screen may lock or turn off. The current installation has been verified with the lid closed and no external monitor attached.

The job backs up both shares incrementally. It uses normal rsync size/time selection, preserves replaced files in a run-specific `_Versions` directory, and does not prune old versions or logs automatically. Review available space periodically before deciding on a retention policy.

Useful read-only checks:

```sh
ssh plex-server 'mount | grep -E "NASBackup|smbfs"'
ssh plex-server 'tail -80 /Users/plex/Library/Logs/NASBackup.log'
ssh plex-server 'pgrep -afil "Plex Media Server|Plex Tuner Service"'
```

## Troubleshooting

### `Operation not permitted` creating `_Versions`

Enable Full Disk Access for `/bin/bash` as described above, then repeat the manual LaunchAgent test. Do not reinstall.

### `NASBackup not mounted with expected UUID`

Connect the expected external volume and confirm its UUID with `diskutil info /Volumes/NASBackup`. Do not substitute another volume.

### `could not verify the expected Public/oem mount`

Restore the existing SMB mount using the normal Finder/Keychain connection. The script refuses to copy when a share is absent or mounted from an unexpected source.

### Plex is running but the backup fails

Treat Plex and the backup job as separate services. Check the backup log and mounts first. Do not change Plex libraries or rescan merely because a backup run failed.

## Verified reference result

The procedure was validated on December 19, 2026. The automatic run started at 02:00:00 PST, completed Public at 02:03:31, completed oem at 02:17:57, logged `ALL NAS BACKUPS SUCCESSFUL`, and exited with launchd status 0. Public transferred no files; oem transferred 10 files. Plex Media Server and Plex Tuner Service were running afterward. No checksum test, restore test, backup deletion, or Plex configuration change was part of this validation.
