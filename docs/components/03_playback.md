# 3. Verify household playback

## Step 1 — Sonos local library

Sonos reads Public over SMB independently of Plex. Inspect the saved network folder and account in the Sonos music library settings. The candidate path was `\\192.168.1.12\Public\MusicLibrary` and oem was discussed. Verify both before reusing them. Keep credentials private.

For a rebuild, add the confirmed network folder once, update the Sonos music index and browse the local library. Queue two tracks. Play the first, ask Sonos Voice Control for the next song and confirm the second begins.

## Step 2 — Plexamp and CarPlay

Select the personal server in Plexamp on the iPhone. Play an album on home Wi-Fi. With Wi-Fi off, stream a different uncached track over cellular and restore Wi-Fi afterward. Record the server’s remote access mode separately. Prior playback alone does not establish port forwarding or account entitlements. With the car parked, connect the iPhone to CarPlay and verify Plexamp audio through the car.

## Step 3 — Roku Stick

Open Plex on the TV, select the personal server and play an item. Confirm audible playback. If Sonos works but Plex clients fail, check the Intel Mac’s mount and Plex index first. If only Sonos fails, inspect its saved share and independent index.
