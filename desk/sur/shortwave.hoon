::  shortwave: shared types
::
|%
::  pos: where in the track the comment sits, in ms
+$  comment  [id=@ud who=ship at=@da pos=@ud text=@t]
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
  ==
+$  tracks  (map @ud track)
::  facts on /v1/tracks: everything, then each change
+$  update
  $%  [%init =tracks]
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
  $%  [%comment pos=@ud text=@t]
      [%uncomment cid=@ud]
      [%like on=?]
      [%heard ~]
  ==
--
