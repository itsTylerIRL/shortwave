# Shortwave

Share music from your own Urbit ship. Upload mp3 and wav files to your S3 bucket, tune in to other ships, and comment right on the waveform.

![feed](docs/feed.png)

- **Your bucket holds the files.** Uploads go straight from the browser to the S3 bucket in `%storage`, the one Tlon uses. Each ship uses its own bucket and keys; nobody can upload to yours. The ship keeps the titles, waveforms, likes and comments.
- **Every ship is a station.** Type a ship to look at its tracks; follow it to keep it on the dial and in your feed. New tracks, likes and comments arrive live.
- **Comments sit at a moment in the track** and pop up as it plays. They are pokes, so ames vouches for who wrote them. You can delete any comment on your tracks, and block ships.
- **Playlists** hold songs from any ship: your own albums, or things you've collected. Dropping in a batch of files can make one from their album tag. Collected songs stay on their owner's bucket and follow the owner's edits; if they delete one, it drops out.
- **Public links, if you want them.** Make one track or your whole page public and anyone can open it in a browser, no Urbit needed: `/shortwave/<id>` and `/shortwave` on your ship. Visitors log in with their ship only to like or comment. Playlists can have public links too (`/shortwave/list/<id>`), which bring your own songs along; other ships' songs only show if those ships made them public. Everything is off until you turn it on.
- Titles, artists and cover art are read from the file's ID3 tags.
- Space plays and pauses; the arrow keys skip 5 seconds.

## What the bucket needs

- **Public reads.** Other ships play the file from its public address. Shortwave asks for `public-read` on each upload and checks the result before sharing. Anyone with the address can fetch the file.
- **CORS** that lets your ship's address `PUT`. If uploads are refused, the page offers a rule to copy.
- Storage hosted by Tlon isn't supported.

## Install from source

```
|new-desk %shortwave
|mount %shortwave
```

Copy `desk/` over the mounted desk, then:

```
|commit %shortwave
|install our %shortwave
```

It runs at `/apps/shortwave`. `./dev.sh [pier] [tmux-session]` does the copy and commit.

## How it works

`desk/app/shortwave.hoon` publishes your tracks and playlists on `/v2/station`: everything first, then each change. Listeners run the same `+apply` on those changes as the host does. Likes, comments and listens are `%shortwave-action` pokes to the host. Listens are counted once per ship, and only the count is published.

MIT
