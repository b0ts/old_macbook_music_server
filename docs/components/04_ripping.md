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

1. Copy the rip to a disposable working folder if Picard's move or rename settings have not yet been tested.
2. In Picard, disable automatic move and rename for the first trial. Load only this album, cluster it, use Lookup, and compare the selected release with the physical booklet.
3. Confirm edition, disc number, track numbers, titles, album artist, individual artists and artwork. For compilations, preserve the shared album artist (often `Various Artists`) and each track's performer.
4. Save one confirmed track, close and reopen it, and verify that the tags and path are correct. Then save the remaining confirmed tracks.
5. Move the reviewed album into `/Users/plex/Music/Rips/Tagged`. Keep uncertain matches in `Rejected` until resolved.

A suitable layout is `Artist/Album/01 Track.flac`; preserve disc numbers for multi-disc releases. Do not overwrite an existing album without reviewing the edition and filenames first.

## Step 4 — Publish one reviewed album to Plex

Before copying, confirm that the destination is still the intended mounted share:

```bash
mount | grep '/Volumes/Public'
test -d /Volumes/Public/MusicLibrary && test -w /Volumes/Public/MusicLibrary
```

Copy only the approved album from `Tagged` into `/Volumes/Public/MusicLibrary`. Stop if the artist or album directory already exists unexpectedly. Ask Plex to scan the affected library, then check the Plex log and play at least the first, middle and last track. Check track order, grouping, artwork and multi-disc behavior. Sonos indexing is a separate check.

Do not add `/Users/plex/Music/Rips` as a second Plex library source. It is staging only; the existing Plex library remains rooted at the organized Public tree.

## Step 5 — Record the trial

Record the disc, drive, ripper and version, output format, verification result, Picard release, destination path, Plex scan result and playback result in [test results](../04_test_results.md). Start with one ordinary album, then test one compilation such as Lilith Fair or KFOG before batch ripping.

Time Machine protects the i7's local staging folders according to its normal selection. The approved album on Public is protected by the NAS backup job. Keep the disc until both the staged files and the Plex playback have been reviewed.
