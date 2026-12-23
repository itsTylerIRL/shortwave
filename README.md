# Shortwave

Share music from your own Urbit ship. Upload mp3 and wav files to your S3 bucket, tune in to other ships, and comment right on the waveform.

![feed](docs/feed.png)

- **Your bucket holds the files.** Uploads go straight from the browser to the S3 bucket in `%storage`, the one Tlon uses. Each ship uses its own bucket and keys; nobody can upload to yours. The ship keeps the titles, waveforms, likes and comments.
- **Every ship is a station.** Type a ship to look at its tracks; follow it to keep it on the dial and in your feed. New tracks, likes and comments arrive live.
- **Comments sit at a moment in the track** and pop up as it plays. Click the waveform where yours should go; it shows there while you write. Drag it to adjust, or press **Move to** to bring it to where the song is now. They are pokes, so ames vouches for who wrote them. You can delete any comment on your tracks, and block ships.
- **Replies** sit under the comment they answer, and pop up with it on the waveform.
- **People** shows which of your [%pals](https://github.com/Fang-/suite) have Shortwave and how much they have for you to hear. Invite anyone else with a Tlon message; you see it before it's sent.
- **Playlists** hold songs from any ship: your own albums, or things you've collected. Dropping in a batch of files can make one from their album tag. Collected songs stay on their owner's bucket and follow the owner's edits; if they delete one, it drops out.
- **You choose who hears it**, for each track and playlist: **Private** (only you), **Pals** (mutual [%pals](https://github.com/Fang-/suite)), **Urbit** (any ship, the default) or **Public** (anyone with the link, no Urbit needed). Your ship never sends a track to a ship that may not have it.
- **Notifications** for likes, comments and replies open the track. Someone who likes a track, takes it back and likes it again only counts once.
- **In [Vantage](https://github.com/itsTylerIRL/vantage)**, what's playing shows in the header with controls, search finds songs, and a track or playlist can be sent to anyone on Tlon. A link to a song opens in the reader's own Shortwave.
- **Public links** are `/shortwave/<song-name>` and `/shortwave/list/<playlist-name>` on your ship. If you rename something, its old link still works. You can also turn on a web page at `/shortwave` that lists everything Public. Visitors log in with their ship only to like or comment.
- A playlist never opens up a song by itself: people see the songs in it that they may hear. Songs another ship keeps to its pals are never passed on.
- Titles, artists and cover art are read from the file's ID3 tags.
- Space plays and pauses; the arrow keys skip 5 seconds.

## What the bucket needs

- **Public reads.** Other ships play the file from its public address. Shortwave asks for `public-read` on each upload and checks the result before sharing. Anyone with the address can fetch the file, whatever level the track is: levels decide who your ship gives the address to.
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

`desk/app/shortwave.hoon` publishes your tracks and playlists on `/v5/station/<listener>`: everything that listener may see first, then each change. Listeners run the same `+apply` on those changes as the host does. Likes, comments and listens are `%shortwave-action` pokes to the host. Listens are counted once per ship, and only the count is published.

MIT
