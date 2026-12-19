# CD ripping and Plex import

This is the controlled workflow for adding a CD to the Plex music library on the i7. Rip and tag into a private staging area first. Copy an album into the live Plex library only after the disc, tags, artwork and playback have been reviewed.

## Current i7 state

- MusicBrainz Picard is installed at `/Applications/MusicBrainz Picard.app`.
- Private staging folders are ready:
  - `/Users/plex/Music/Rips/Incoming`
  - `/Users/plex/Music/Rips/Tagged`
  - `/Users/plex/Music/Rips/Rejected`
- The live Plex music destination is `/Volumes/Public/MusicLibrary`.
- No optical drive or CD-ripping application was attached or installed during the initial setup check.
- The first test disc, Collie Buddz — *Take It Easy*, was ripped successfully to 12 FLAC tracks and `Take It Easy.log` in `Incoming`. XLD's initial filename pattern included track, artist and title, but did not create the final album folders or artwork.
- Picard successfully matched and organized the test disc into `Tagged/Collie Buddz/Take It Easy/`, with 12 FLAC tracks and `cover.jpg`; only the original XLD log remains in `Incoming`.

## What you need

1. Apple USB SuperDrive or another compatible optical drive connected directly to the i7.
2. A clean audio CD and its booklet or track list.
3. A secure ripper that reports read errors and supports lossless FLAC output. On macOS, use a maintained secure-ripping application such as XLD, or another tool with AccurateRip-style verification. The ripper must write to `/Users/plex/Music/Rips/Incoming`; do not rip directly into `/Volumes/Public/MusicLibrary`.
4. MusicBrainz Picard for matching and tagging.

Keep the original disc until the final files have been reviewed and backed up. Existing MP3 files should remain unchanged; converting them to FLAC cannot restore lost detail.

## Step 1 — Connect and identify the drive

Connect the drive, insert a known audio CD, and confirm that macOS sees it:

```bash
system_profiler SPUSBDataType SPDiscBurningDataType
diskutil list
```

If the disc does not appear, reseat the USB connection, use a powered hub if needed and resolve the drive issue before installing or configuring a ripper. Do not use a data disc or a blank disc as the first test.

## Step 2 — Rip one ordinary album

1. Create a unique folder under `/Users/plex/Music/Rips/Incoming`, such as `Artist - Album`.
2. Configure the ripper for secure extraction, FLAC, embedded or sidecar artwork as supported, and a readable log.
3. Rip the complete disc. Record the application version, encoder settings, disc track count and any read or verification errors.
4. Compare the number of tracks and approximate durations with the booklet. Play the first and last tracks from the staging folder.
5. If the ripper reports an error, keep the extraction in `Incoming`, record the track and do not import the album. Try cleaning the disc or a second read before proceeding.

## Step 3 — Match and tag in Picard

1. In Picard, choose **Add Files** and select the 12 FLAC files in `/Users/plex/Music/Rips/Incoming`. Do not add the `.log` file.
2. Select the files, choose **Cluster**, then **Lookup**. Select the release that matches the physical *Take It Easy* booklet; do not accept a similarly named edition automatically.
3. Confirm edition, disc number, track numbers, titles, album artist, individual artists and artwork. For compilations, preserve the shared album artist (often `Various Artists`) and each track's performer.
4. In Picard's **Options**, enable **Rename files** and **Move files**, set the destination to `/Users/plex/Music/Rips/Tagged`, and enable embedded cover art through the Cover Art Archive provider. Use the standard layout `Album Artist/Album/01 Title.flac`; preserve disc numbers for multi-disc releases.
5. Save one confirmed track first. Close and reopen it, verify that the tags, embedded artwork and path are correct, then save the remaining confirmed tracks.
6. Confirm the album appears under `/Users/plex/Music/Rips/Tagged/<Album Artist>/<Album>/`. Keep uncertain matches in `Rejected` until resolved.

For the first test, the expected result is:

```text
/Users/plex/Music/Rips/Tagged/Collie Buddz/Take It Easy/01 Take It Easy.flac
/Users/plex/Music/Rips/Tagged/Collie Buddz/Take It Easy/cover.jpg
```

A suitable layout is `Artist/Album/01 Track.flac`; preserve disc numbers for multi-disc releases. Do not overwrite an existing album without reviewing the edition and filenames first.

## Step 4 — Publish one reviewed album to Plex

Before copying, confirm that the destination is still the intended mounted share:

```bash
mount | grep '/Volumes/Public'
test -d /Volumes/Public/MusicLibrary && test -w /Volumes/Public/MusicLibrary
```

Copy only the approved album from `Tagged` into `/Volumes/Public/MusicLibrary`. Stop if the artist or album directory already exists unexpectedly. Because Public is an SMB-mounted MyCloud share, make the published album readable by Plex after copying:

```bash
chmod 755 "/Volumes/Public/MusicLibrary/<Album Artist>" "/Volumes/Public/MusicLibrary/<Album Artist>/<Album>"
find "/Volumes/Public/MusicLibrary/<Album Artist>/<Album>" -type f -exec chmod 644 {} +
```

Ask Plex to scan the affected library, then check the Plex log and play at least the first, middle and last track. Check track order, grouping, artwork and multi-disc behavior. Sonos indexing is a separate check.

Do not add `/Users/plex/Music/Rips` as a second Plex library source. It is staging only; the existing Plex library remains rooted at the organized Public tree.

### If Plex shows an empty Music library

If the Music page shows **Manage Libraries** instead of artists or albums, first select the i7's **Plex Media Server** under **More** in Plex Web, then open **Manage Libraries**, select the existing **Music** library, choose **Edit**, and confirm this folder is present:

```text
/Volumes/Public/MusicLibrary
```

Save the library, run **Scan Library Files**, and wait for the scan to finish. If the scan completes but the library is still empty, confirm the new FLAC is readable as the `plex` account, then force a scan from the i7:

```bash
TOKEN=$(cat "$HOME/Library/Application Support/Plex Media Server/.LocalAdminToken")
curl -G -H "X-Plex-Token: $TOKEN" --data-urlencode 'force=1' \
  'http://127.0.0.1:32400/library/sections/<Music section key>/refresh'
```

Refresh Plex Web and select the i7 server again after the scan. Do not create a second Music library and do not add the private `Rips` staging folder. The Public path is the intended Plex source.

## Step 5 — Record the trial

Record the disc, drive, ripper and version, output format, verification result, Picard release, destination path, Plex scan result and playback result in [test results](../04_test_results.md). Start with one ordinary album, then test one compilation such as Lilith Fair or KFOG before batch ripping.

Time Machine protects the i7's local staging folders according to its normal selection. The approved album on Public is protected by the NAS backup job. Keep the disc until both the staged files and the Plex playback have been reviewed.

## First-disc test record

- Disc: Collie Buddz — *Take It Easy*.
- Rip result: 12 FLAC tracks and `Take It Easy.log`; the XLD rip completed.
- Picard result: matched release, organized folders, embedded tags and `cover.jpg` under `Tagged/Collie Buddz/Take It Easy/`.
- Plex publication: copied to `/Volumes/Public/MusicLibrary/Collie Buddz/Take It Easy/`; 12 FLAC files and one cover image verified.
- Plex scan result: after rebooting the i7 to clear a duplicate Plex process, starting Plex in Chrome, and scanning the existing Music library, Plex displayed the previous CDs and the new Collie Buddz album from `/Volumes/Public/MusicLibrary`.
- Remaining check: play the first, middle and last tracks before approving the workflow for more discs.

If Plex shows an empty library even though the NAS files are visible, reboot the i7, start Plex once, select the i7's Plex server in Plex Web, and scan the existing Music library. Do not create a second library or change the NAS root path. A duplicate Plex process can leave the server unable to bind its port and can make the web view appear empty.

## Step 6 — Repeat for multiple CDs

Process one disc completely before starting the next. For each CD:

1. In XLD, set a new empty output folder under `/Users/plex/Music/Rips/Incoming`, such as `Incoming/Artist - Album`.
2. Confirm **FLAC**, **XLD Secure Ripper**, AccurateRip querying and the correct drive before pressing **Rip**.
3. Rip the full disc and wait for the log to finish. Do not eject the disc while XLD is reading it.
4. In Picard, add only that folder's FLAC files, match the correct release, download artwork, and move the reviewed result into `Tagged`.
5. Publish only after the album passes the track-order, artwork and playback checks in Step 4. Then eject the disc and repeat with a new empty `Incoming` folder.

Do not mix tracks from two CDs in one Picard cluster. For a multi-disc set, keep one album folder and retain disc numbers in the filenames and tags.
