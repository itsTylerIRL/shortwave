::  shortwave: shared types
::
|%
::  who may have a thing: only its owner, mutual %pals, any ship, or the
::  whole web
+$  level  ?(%private %pals %urbit %public)
::  pos: where in the track the comment sits, in ms
::  re: the comment this one answers.  threads are one deep, and a reply
::  sits where its thread does
+$  comment  [id=@ud who=ship at=@da pos=@ud text=@t re=(unit @ud)]
::  slug: its name in links, unique on its ship.  chosen by the host
::  peaks: the waveform, two hex digits a bar.  comments: newest first
::  plays: how many ships have listened (which ones stays with the host)
+$  track
  $:  id=@ud
      title=@t
      artist=@t
      about=@t
      audio=@t
      art=@t
      type=@t
      size=@ud
      ms=@ud
      peaks=@t
      at=@da
      plays=@ud
      likes=(set ship)
      comments=(list comment)
      =level
      slug=@t
  ==
+$  tracks  (map @ud track)
::  a song in a playlist, from any ship.  the track is a copy without its
::  likes and comments, kept up to date by the playlist's host
+$  item  [who=ship =track]
+$  playlist
  $:  id=@ud
      title=@t
      about=@t
      art=@t
      at=@da
      =level
      slug=@t
      items=(list item)
  ==
+$  playlists  (map @ud playlist)
+$  station  [=tracks lists=playlists]
::  facts on /v5/station/<listener>: everything they may see, then changes
+$  update
  $%  [%init =station]
      [%list =playlist]
      [%unlist id=@ud]
      [%track =track]
      [%gone id=@ud]
      [%comment id=@ud =comment]
      [%uncomment id=@ud cid=@ud]
      [%like id=@ud who=ship on=?]
      [%plays id=@ud n=@ud]
  ==
::  pokes from any ship, about one of the host's tracks
+$  action  [id=@ud =deed]
+$  deed
  $%  [%comment pos=@ud text=@t re=(unit @ud)]
      [%uncomment cid=@ud]
      [%like on=?]
      [%heard ~]
  ==
--
