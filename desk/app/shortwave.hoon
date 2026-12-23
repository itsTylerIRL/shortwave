::  shortwave: share audio from your ship
::
::    the files live in the s3 bucket %storage has the keys to; the ship
::    holds everything else: titles, waveforms, likes and comments.  each
::    ship hosts its own tracks and sends each listener what it
::    may have on /v5/station/<listener>.  liking,
::    commenting and listening are pokes to the host, so ames vouches for
::    who did it, and the host passes the change on to everyone tuned in.
::
::    web ui at /apps/shortwave, owner only:
::
::      GET   /api/state
::      GET   /api/search?q= songs by title or artist, for vantage
::      POST  /api/act       {do, ...}, see +act
::      POST  /api/delete    {url}: a presigned DELETE, sent from the ship
::                           because buckets seldom let web pages do it
::
::    playlists hold songs from any ship.  the ship stays tuned to every
::    host it has songs from, so its copies follow theirs: see +settle
::
::    public pages at /shortwave, for what the owner has made public:
::
::      GET   /shortwave             every track, if the whole page is public
::      GET   /shortwave/<id>        one track
::      GET   /shortwave/list/<id>   a playlist
::      GET   /shortwave/api/state   and /<id>, /list/<id>
::      POST  /shortwave/api/act     like, comment; needs an urbit login
::
/-  *shortwave
/+  default-agent, dbug, server
|%
::  follow: kept in the feed; otherwise we're only having a look
::  status: %wait no answer yet, %live, %nope they refused us
+$  sub   [follow=? status=?(%wait %live %nope) =tracks lists=playlists]
+$  file  [bucket=@t key=@t]
+$  versioned-state  $%(state-0 state-1 state-2 state-3 state-4 state-5 state-6)
::  comments before replies, and what held them
+$  comment-4   [id=@ud who=ship at=@da pos=@ud text=@t]
+$  track-4
  $:  id=@ud  title=@t  artist=@t  about=@t  audio=@t  art=@t  type=@t
      size=@ud  ms=@ud  peaks=@t  at=@da  plays=@ud  likes=(set ship)
      comments=(list comment-4)  =level  slug=@t
  ==
+$  tracks-4    (map @ud track-4)
+$  item-4      [who=ship track=track-4]
+$  playlist-4  [id=@ud title=@t about=@t art=@t at=@da =level slug=@t items=(list item-4)]
+$  lists-4     (map @ud playlist-4)
+$  sub-4       [follow=? status=?(%wait %live %nope) tracks=tracks-4 lists=lists-4]
::  things before they had a .slug
+$  track-3
  $:  id=@ud  title=@t  artist=@t  about=@t  audio=@t  art=@t  type=@t
      size=@ud  ms=@ud  peaks=@t  at=@da  plays=@ud  likes=(set ship)
      comments=(list comment-4)  =level
  ==
+$  tracks-3    (map @ud track-3)
+$  item-3      [who=ship track=track-3]
+$  playlist-3  [id=@ud title=@t about=@t art=@t at=@da =level items=(list item-3)]
+$  lists-3     (map @ud playlist-3)
+$  sub-3       [follow=? status=?(%wait %live %nope) tracks=tracks-3 lists=lists-3]
::  tracks when they were only open to the web, or not
+$  track-2
  $:  id=@ud  title=@t  artist=@t  about=@t  audio=@t  art=@t  type=@t
      size=@ud  ms=@ud  peaks=@t  at=@da  plays=@ud  likes=(set ship)
      comments=(list comment-4)  open=?
  ==
+$  tracks-2    (map @ud track-2)
+$  item-2      [who=ship track=track-2]
+$  playlist-2  [id=@ud title=@t about=@t art=@t at=@da items=(list item-2)]
+$  lists-2     (map @ud playlist-2)
+$  sub-2       [follow=? status=?(%wait %live %nope) tracks=tracks-2 lists=lists-2]
::  tracks before they had .open
+$  track-1
  $:  id=@ud  title=@t  artist=@t  about=@t  audio=@t  art=@t  type=@t
      size=@ud  ms=@ud  peaks=@t  at=@da  plays=@ud  likes=(set ship)
      comments=(list comment-4)
  ==
+$  tracks-1  (map @ud track-1)
+$  sub-1     [follow=? status=?(%wait %live %nope) tracks=tracks-1]
+$  state-0
  $:  %0
      next=@ud
      mine=tracks-1
      files=(map @ud (list file))
      heard=(jug @ud ship)
      blocked=(set ship)
      subs=(map ship sub-1)
  ==
+$  state-1
  $:  %1
      next=@ud
      mine=tracks-1
      files=(map @ud (list file))
      heard=(jug @ud ship)
      blocked=(set ship)
      subs=(map ship sub-1)
      open=(set @ud)
      front=?
  ==
+$  state-2
  $:  %2
      next=@ud
      mine=tracks-2
      lists=lists-2
      files=(map @ud (list file))
      heard=(jug @ud ship)
      blocked=(set ship)
      subs=(map ship sub-2)
      open=(set @ud)
      open-lists=(set @ud)
      front=?
  ==
+$  state-3
  $:  %3
      next=@ud
      mine=tracks-3
      lists=lists-3
      files=(map @ud (list file))
      heard=(jug @ud ship)
      blocked=(set ship)
      subs=(map ship sub-3)
      mutual=(set ship)
      front=?
  ==
+$  state-4
  $:  %4
      next=@ud
      mine=tracks-4
      lists=lists-4
      names=(map @t @ud)
      list-names=(map @t @ud)
      files=(map @ud (list file))
      heard=(jug @ud ship)
      blocked=(set ship)
      subs=(map ship sub-4)
      mutual=(set ship)
      front=?
  ==
::  mutual: our mutual pals, when we last looked
::  front: is there a web page listing what's %public?
::  names, list-names: every slug our things have had, so old links still work
::  found: pals who have %shortwave, and how many tracks they have for us
+$  state-5
  $:  %5
      next=@ud
      mine=tracks
      lists=playlists
      names=(map @t @ud)
      list-names=(map @t @ud)
      files=(map @ud (list file))
      heard=(jug @ud ship)
      blocked=(set ship)
      subs=(map ship sub)
      mutual=(set ship)
      front=?
      found=(map ship @ud)
  ==
::  liked: who has ever liked a track of ours, so we're told just once
+$  state-6
  $:  %6
      next=@ud
      mine=tracks
      lists=playlists
      names=(map @t @ud)
      list-names=(map @t @ud)
      files=(map @ud (list file))
      heard=(jug @ud ship)
      blocked=(set ship)
      subs=(map ship sub)
      mutual=(set ship)
      front=?
      found=(map ship @ud)
      liked=(jug @ud ship)
  ==
+$  card  card:agent:gall
::  mirrors of %hark's new-yarn action (sur/hark.hoon on %landscape)
+$  hark-flag     (pair ship term)
+$  hark-rope     [gop=(unit hark-flag) can=(unit (pair term hark-flag)) des=desk ted=path]
+$  hark-content  $@(@t $%([%ship p=ship] [%emph p=cord]))
+$  hark-action-1
  $:  %new-yarn
      all=?
      desk=?
      rop=hark-rope
      con=(list hark-content)
      wer=path
      but=(unit [title=cord handler=path])
  ==
++  max-comments  2.000
++  max-items     500
--
::
%-  agent:dbug
=|  state-6
=*  state  -
^-  agent:gall
=<
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %|) bowl)
    hc    ~(. +> bowl)
::
++  on-init
  ^-  (quip card _this)
  :_  this(next 1, front |, mutual mutuals:hc)
  %+  weld  (weld pals-watch:hc hails:hc)
  ^-  (list card)
  :~  [%pass /eyre/connect %arvo %e %connect [~ /apps/shortwave] dap.bowl]
      [%pass /eyre/connect %arvo %e %connect [~ /shortwave] dap.bowl]
  ==
::
++  on-save  !>(state)
++  on-load
  |=  =vase
  ^-  (quip card _this)
  =/  old  !<(versioned-state vase)
  =?  old  ?=(%5 -.old)  (from-5:hc old)
  ?:  ?=(%6 -.old)
    =.  state  old
    =^  cards  state  (retry:hc ~(tap in ~(key by subs)))
    [:(weld cards pals-watch:hc hails:hc) this]
  =/  four=state-4
    ?<  ?=(%5 -.old)
    ?:  ?=(%4 -.old)  old
    %-  from-3:hc
    ?:  ?=(%3 -.old)  old
    %-  from-2:hc
    ?:  ?=(%2 -.old)  old
    ?:  ?=(%1 -.old)  (from-1:hc old)
    (from-1:hc [%1 next.old mine.old files.old heard.old blocked.old subs.old ~ |])
  =.  state  (from-4:hc four)
  =^  cards  state  settle:hc
  ::  the old subscriptions spoke the old format
  ::
  =/  hosts=(list ship)  ~(tap in ~(key by subs))
  =/  off=(list card)    (turn hosts leave:hc)
  =/  on=(list card)     (turn hosts watch:hc)
  =/  more=(list card)
    :~  [%pass /eyre/connect %arvo %e %connect [~ /shortwave] dap.bowl]
        [%give %kick ~[/v1/tracks /v2/station] ~]
    ==
  =.  more
    %+  weld  more
    %+  murn  ~(val by sup.bowl)
    |=  [who=ship =path]
    ^-  (unit card)
    ?.(?=([?(%v3 %v4) %station @ ~] path) ~ `[%give %kick ~[path] ~])
  [:(weld cards more pals-watch:hc hails:hc off on) this]
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ?+    mark  (on-poke:def mark vase)
      %handle-http-request
    =+  !<([eyre-id=@ta req=inbound-request:eyre] vase)
    =^  cards  state  (handle:hc eyre-id req)
    [cards this]
  ::
      %shortwave-action
    =^  cards  state  (take:hc src.bowl !<(action vase))
    [cards this]
  ==
::
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?+    path  (on-watch:def path)
      [%http-response @ ~]  `this
      [%ui ~]               ?>(=(our src):bowl `this)
  ::
  ::  a pal wonders if we're here.  answering tells them no more than how
  ::  many tracks they could already see
  ::
      [%v1 %hello @ ~]
    ?>  =(src.bowl (slav %p i.t.t.path))
    ?<  (~(has in blocked) src.bowl)
    :_  this
    ::  they clearly have it, so ask back if they hadn't answered before
    ::
    :_  hails:hc
    [%give %fact ~ %shortwave-hello !>(~(wyt by tracks:(view:hc src.bowl)))]
  ::
      [%v5 %station @ ~]
    ?>  =(src.bowl (slav %p i.t.t.path))
    ?<  (~(has in blocked) src.bowl)
    :_  this
    [%give %fact ~ %shortwave-update !>(`update`[%init (view:hc src.bowl)])]~
  ==
::
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?+    wire  (on-agent:def wire sign)
      [%hark ~]  `this
  ::
  ::  %pals changed: someone may have come into or out of earshot
  ::
      [%pals @ ~]
    ?+    -.sign  `this
        %kick  [pals-watch:hc this]
        %fact
      =^  cards  state  regard:hc
      [cards this]
    ==
  ::
  ::  a pal's ship says it has %shortwave.  one without it can't answer, but
  ::  will once it does
  ::
      [%hail @ ~]
    =/  who  (slav %p i.t.wire)
    ?+    -.sign  `this
        %fact
      ?.  ?=(%shortwave-hello p.cage.sign)  `this
      =.  found  (~(put by found) who !<(@ud q.cage.sign))
      [~[ui-people:hc] this]
    ::
        %kick
      =.  found  (~(del by found) who)
      [~[ui-people:hc (later:hc who)] this]
    ::
        %watch-ack
      ?~  p.sign  `this
      =.  found  (~(del by found) who)
      [~[ui-people:hc (later:hc who)] this]
    ==
  ::
  ::  a like or comment the host turned down
  ::
      [%act @ ~]
    ?.  ?=([%poke-ack ~ *] sign)  `this
    :_  this
    [%give %fact ~[/ui] %json !>((frond:enjs:format %refused s+i.t.wire))]~
  ::
      [%tune @ ~]
    =/  who  (slav %p i.t.wire)
    =/  s  (~(get by subs) who)
    ?~  s  `this
    ?-    -.sign
        %poke-ack  `this
        %kick      [[(watch:hc who)]~ this]
        %watch-ack
      ::  it's only live once we've heard what they have
      ::
      ?~  p.sign  `this
      =.  u.s  u.s(status %nope, tracks ~, lists ~)
      :_  this(subs (~(put by subs) who u.s))
      ~[(ui-sub:hc who u.s) (later:hc who)]
    ::
        %fact
      ?.  ?=(%shortwave-update p.cage.sign)  `this
      =/  u  !<(update q.cage.sign)
      =/  n  (apply:hc [tracks.u.s lists.u.s] u)
      =.  u.s  u.s(status %live, tracks tracks.n, lists lists.n)
      =.  subs  (~(put by subs) who u.s)
      =/  say  ?:(?=(%init -.u) (ui-sub:hc who u.s) (ui:hc who u))
      ?:  ?=(%comment -.u)  [[say (told:hc who tracks.u.s id.u comment.u)] this]
      ?.  ?=(?(%init %track %gone) -.u)  [~[say] this]
      =^  cards  state  settle:hc
      [[say cards] this]
    ==
  ==
::
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?+    wire  (on-arvo:def wire sign-arvo)
      [%eyre %connect ~]  `this
      [%again @ ~]
    =^  cards  state  (retry:hc ~[(slav %p i.t.wire)])
    [(weld cards hails:hc) this]
  ::
      [%s3 @ ~]
    ?.  ?=([%iris %http-response *] sign-arvo)  `this
    =/  res  client-response.sign-arvo
    ?:  ?=(%progress -.res)  `this
    :_  this
    %+  give-simple-payload:app:server  i.t.wire
    [[?:(?=(%cancel -.res) 502 status-code.response-header.res) ~] ~]
  ==
::
++  on-peek
  |=  =path
  ^-  (unit (unit cage))
  ?+  path  (on-peek:def path)
    [%x %state ~]  ``json+!>(state-json:hc)
  ==
++  on-leave  on-leave:def
++  on-fail   on-fail:def
--
::
|_  =bowl:gall
::  +from-5: we remember who has liked what
::
++  from-5
  |=  old=state-5
  ^-  state-6
  =/  liked=(jug @ud ship)  (~(run by mine.old) |=(t=track likes.t))
  :*  %6  next.old  mine.old  lists.old  names.old  list-names.old
      files.old  heard.old  blocked.old  subs.old  mutual.old  front.old
      found.old  liked
  ==
::  +from-4: comments can answer each other
::
++  from-4
  |=  old=state-4
  ^-  state-6
  =/  ts=(list track-4)     ~(val by mine.old)
  =/  ls=(list playlist-4)  ~(val by lists.old)
  =/  ss  ~(tap by subs.old)
  =/  up
    |=  t=track-4
    ^-  track
    =/  cs=(list comment)
      (turn comments.t |=(c=comment-4 [id.c who.c at.c pos.c text.c ~]))
    :*  id.t  title.t  artist.t  about.t  audio.t  art.t  type.t  size.t
        ms.t  peaks.t  at.t  plays.t  likes.t  cs  level.t  slug.t
    ==
  =|  new=state-6
  =:  next.new        next.old
      names.new       names.old
      list-names.new  list-names.old
      files.new       files.old
      heard.new       heard.old
      blocked.new     blocked.old
      mutual.new      mutual.old
      front.new       front.old
    ==
  |-  ^-  state-6
  ?^  ts  $(ts t.ts, mine.new (~(put by mine.new) id.i.ts (up i.ts)))
  ?^  ls
    =/  l=playlist-4  i.ls
    =/  is=(list item)  (turn items.l |=(i=item-4 [who.i (up track.i)]))
    =/  p=playlist  [id.l title.l about.l art.l at.l level.l slug.l is]
    $(ls t.ls, lists.new (~(put by lists.new) id.p p))
  ?~  ss  new(liked (~(run by mine.new) |=(t=track likes.t)))
  $(ss t.ss, subs.new (~(put by subs.new) p.i.ss [follow.q.i.ss %wait ~ ~]))
::  +from-3: things get names for their links, oldest first
::
++  from-3
  |=  old=state-3
  ^-  state-4
  =/  ts=(list track-3)
    (sort ~(val by mine.old) |=([a=track-3 b=track-3] (lth id.a id.b)))
  =/  ls=(list playlist-3)
    (sort ~(val by lists.old) |=([a=playlist-3 b=playlist-3] (lth id.a id.b)))
  =/  ss  ~(tap by subs.old)
  =/  up
    |=  [t=track-3 slug=@t]
    ^-  track-4
    :*  id.t  title.t  artist.t  about.t  audio.t  art.t  type.t  size.t
        ms.t  peaks.t  at.t  plays.t  likes.t  comments.t  level.t  slug
    ==
  =|  new=state-4
  =:  next.new     next.old
      files.new    files.old
      heard.new    heard.old
      blocked.new  blocked.old
      mutual.new   mutual.old
      front.new    front.old
    ==
  |-  ^-  state-4
  ?^  ts
    =/  t=track-3  i.ts
    =/  s=@t  (pick-slug names.new id.t title.t "track")
    =.  names.new  (~(put by names.new) s id.t)
    $(ts t.ts, mine.new (~(put by mine.new) id.t (up t s)))
  ?^  ls
    =/  l=playlist-3  i.ls
    =/  s=@t  (pick-slug list-names.new id.l title.l "playlist")
    =.  list-names.new  (~(put by list-names.new) s id.l)
    ::  +settle fills in the songs' own slugs
    ::
    =/  is=(list item-4)  (turn items.l |=(i=item-3 [who.i (up track.i '')]))
    =/  p=playlist-4  [id.l title.l about.l art.l at.l level.l s is]
    $(ls t.ls, lists.new (~(put by lists.new) id.p p))
  ?~  ss  new
  $(ss t.ss, subs.new (~(put by subs.new) p.i.ss [follow.q.i.ss %wait ~ ~]))
::  +from-2: .open becomes a level.  nobody can see more than before
::
++  from-2
  |=  two=state-2
  ^-  state-3
  =/  ts  ~(val by mine.two)
  =/  ls  ~(val by lists.two)
  =/  ss  ~(tap by subs.two)
  =/  up
    |=  t=track-2
    ^-  track-3
    :*  id.t  title.t  artist.t  about.t  audio.t  art.t  type.t  size.t
        ms.t  peaks.t  at.t  plays.t  likes.t  comments.t
        ?:(open.t %public %urbit)
    ==
  =|  new=state-3
  =:  next.new     next.two
      files.new    files.two
      heard.new    heard.two
      blocked.new  blocked.two
      front.new    front.two
      mutual.new   mutuals
    ==
  |-  ^-  state-3
  ?^  ts  $(ts t.ts, mine.new (~(put by mine.new) id.i.ts (up i.ts)))
  ?^  ls
    =*  l  i.ls
    =/  =level  ?:(|(front.two (~(has in open-lists.two) id.l)) %public %urbit)
    =/  is=(list item-3)  (turn items.l |=(i=item-2 [who.i (up track.i)]))
    =/  p=playlist-3  [id.l title.l about.l art.l at.l level is]
    $(ls t.ls, lists.new (~(put by lists.new) id.p p))
  ?~  ss  new
  $(ss t.ss, subs.new (~(put by subs.new) p.i.ss [follow.q.i.ss %wait ~ ~]))
::  +from-1: tracks gain .open; what other ships had, we ask for again
::
++  from-1
  |=  one=state-1
  ^-  state-2
  =/  ts  ~(val by mine.one)
  =/  ss  ~(tap by subs.one)
  =|  two=state-2
  =:  next.two     next.one
      files.two    files.one
      heard.two    heard.one
      blocked.two  blocked.one
      open.two     open.one
      front.two    front.one
    ==
  |-  ^-  state-2
  ?^  ts
    =/  t  i.ts
    =/  new=track-2
      :*  id.t  title.t  artist.t  about.t  audio.t  art.t  type.t  size.t
          ms.t  peaks.t  at.t  plays.t  likes.t  comments.t
          |(front.one (~(has in open.one) id.t))
      ==
    $(ts t.ts, mine.two (~(put by mine.two) id.new new))
  ?~  ss  two
  $(ss t.ss, subs.two (~(put by subs.two) p.i.ss [follow.q.i.ss %wait ~ ~]))
::  +apply: what an update does to a ship's tracks.  hosts and listeners
::  both run this, so they can't drift apart
::
++  apply
  |=  [s=station u=update]
  ^-  station
  =/  with
    |=  [id=@ud f=$-(track track)]
    =/  t  (~(get by tracks.s) id)
    ?~(t s s(tracks (~(put by tracks.s) id (f u.t))))
  ?-    -.u
      %init    station.u
      %track   s(tracks (~(put by tracks.s) id.track.u track.u))
      %gone    s(tracks (~(del by tracks.s) id.u))
      %list    s(lists (~(put by lists.s) id.playlist.u playlist.u))
      %unlist  s(lists (~(del by lists.s) id.u))
      %plays  (with id.u |=(t=track t(plays n.u)))
      %comment
    (with id.u |=(t=track t(comments [comment.u comments.t])))
      %uncomment
    (with id.u |=(t=track t(comments (skip comments.t |=(c=comment |(=(id.c cid.u) =(re.c `cid.u)))))))
      %like
    %+  with  id.u
    |=(t=track t(likes ?:(on.u (~(put in likes.t) who.u) (~(del in likes.t) who.u))))
  ==
::  +spread: change something of ours, and tell everyone who may know.
::  someone who loses sight of a thing hears that it's gone; someone who
::  never could see it hears nothing at all
::
++  spread
  |=  u=update
  ^-  (quip card state-6)
  =^  u  state  (christen u)
  =/  old=station  [mine lists]
  =/  new=station  (apply old u)
  :_  state(mine tracks.new, lists lists.new)
  :-  (ui our.bowl u)
  %+  weld  (tell-all & old new u)
  %+  weld  (tell-all | old new u)
  (weld (recount & old new) (recount | old new))
::  +recount: pals who asked if we're here hear when there's more or less
::  for them
::
++  recount
  |=  [pal=? old=station new=station]
  ^-  (list card)
  =/  n
    |=  s=station
    (lent (skim ~(val by tracks.s) |=(t=track (may pal level.t))))
  ?:  =((n old) (n new))  ~
  =/  to=(list path)
    %+  murn  ~(val by sup.bowl)
    |=  [who=ship =path]
    ?.  &(?=([%v1 %hello @ ~] path) =(pal (~(has in mutual) who)))  ~
    `path
  ?~  to  ~
  [%give %fact to %shortwave-hello !>((n new))]~
::  +christen: see that a thing has a slug, and forget those of what's gone.
::  a new title gets a new one; the last still leads here
::
++  christen
  |=  u=update
  ^-  [update state-6]
  ?+    -.u  [u state]
      %track
    =/  was  (~(get by mine) id.track.u)
    ?:  &(?=(^ was) =((slugify title.u.was) (slugify title.track.u)))
      [u(slug.track slug.u.was) state]
    =/  s  (pick-slug names id.track.u title.track.u "track")
    [u(slug.track s) state(names (~(put by names) s id.track.u))]
  ::
      %list
    =/  was  (~(get by lists) id.playlist.u)
    ?:  &(?=(^ was) =((slugify title.u.was) (slugify title.playlist.u)))
      [u(slug.playlist slug.u.was) state]
    =/  s  (pick-slug list-names id.playlist.u title.playlist.u "playlist")
    [u(slug.playlist s) state(list-names (~(put by list-names) s id.playlist.u))]
  ::
      %gone    [u state(names (unname names id.u))]
      %unlist  [u state(list-names (unname list-names id.u))]
  ==
++  unname
  |=  [all=(map @t @ud) id=@ud]
  ^-  (map @t @ud)
  (~(gas by *(map @t @ud)) (skip ~(tap by all) |=([@t n=@ud] =(n id))))
::  +pick-slug: the title's slug, numbered if something else has it
::
++  pick-slug
  |=  [all=(map @t @ud) id=@ud title=@t or=tape]
  ^-  @t
  =/  base=tape  (slugify title)
  =.  base  ?:(=(~ base) or base)
  =/  ours=(set @t)
    %-  silt
    ^-  (list @t)
    :~  'app'  's3'  'audio'  'sigil'  'style'  'icon'  'api'  'list'
        'signed'  'signed-in'
    ==
  =/  n=@ud  1
  |-  ^-  @t
  =/  try=@t  (crip ?:(=(1 n) base "{base}-{(a-co:co n)}"))
  =/  has  (~(get by all) try)
  ?:  &(!(~(has in ours) try) |(?=(~ has) =(id u.has)))  try
  $(n +(n))
::  +slugify: lowercase letters, digits and single hyphens.  accents come
::  off latin; other scripts stay as they are
::
++  slugify
  |=  title=@t
  ^-  tape
  =/  r  (mule |.((tuba (trip title))))
  =/  cs=(list @)  ?:(?=(%| -.r) ~ p.r)
  =|  out=tape
  =|  n=@ud
  ::  gap: a hyphen is due before the next letter
  ::
  =/  gap=?  |
  |-  ^-  tape
  ?~  cs  (flop out)
  ?:  (gte n 60)  (flop out)
  =/  c=@  (plain i.cs)
  ?:  =(0 c)  $(cs t.cs)
  ?:  =(1 c)  $(cs t.cs, gap !=(0 n))
  =/  new=tape  ?.(gap out (weld "-" out))
  $(cs t.cs, n +(n), gap |, out `tape`(weld (flop (trip (tuft c))) new))
::  +plain: a lowercase letter or digit.  0 for apostrophes and loose
::  accents, which leave no gap; 1 for anything else
::
++  plain
  |=  c=@
  ^-  @
  =/  latin=tape
    ;:  weld
      "aaaaaaaceeeeiiiidnooooo-ouuuuyps"
      "aaaaaaaceeeeiiiidnooooo-ouuuuypy"
      "aaaaaaccccccccddddeeeeeeeeeegggggggghhhhiiiiiiiiiiiijjkkklllllll"
      "lllnnnnnnnnnoooooooorrrrrrssssssssttttttuuuuuuuuuuuuwwyyyzzzzzzs"
    ==
  ?:  |(=(39 c) =(0x2019 c) &((gte c 0x300) (lte c 0x36f)))  0
  =/  d=@
    ?:  &((gte c 'A') (lte c 'Z'))  (add c 32)
    ?:  &((gte c 0xc0) (lte c 0x17f))  (snag (^sub c 0xc0) latin)
    c
  ?:  |(&((gte d 'a') (lte d 'z')) &((gte d '0') (lte d '9')))  d
  ::  greek and cyrillic capitals
  ::
  ?:  |(&((gte d 0x391) (lte d 0x3a9)) &((gte d 0x410) (lte d 0x42f)))  (add d 32)
  ?:  &((gte d 0x400) (lte d 0x40f))  (add d 80)
  ::  marks, spaces, symbols and emoji
  ::
  ?:  ?|  (lth d 0x180)
          &((gte d 0x2000) (lte d 0x2bff))
          &((gte d 0x3000) (lte d 0x3004))
          &((gte d 0x3008) (lte d 0x3020))
          =(0x30fb d)
          &((gte d 0xd800) (lte d 0xf8ff))
          &((gte d 0xfe00) (lte d 0xfe6f))
          &((gte d 0xff00) (lte d 0xff0f))
          &((gte d 0xff1a) (lte d 0xff20))
          &((gte d 0xff3b) (lte d 0xff40))
          &((gte d 0xff5b) (lte d 0xff65))
          &((gte d 0xfff0) (lte d 0xffff))
          &((gte d 0x1.f000) (lte d 0x1.faff))
          (gte d 0xe.0000)
      ==
    1
  d
::  +called: what a link means.  links were once plain ids
::
++  called
  |=  [all=(map @t @ud) s=@t]
  ^-  (unit @ud)
  =/  id  (~(get by all) s)
  ?^(id id (rush s dem))
::  +tell-all: an update as our pals see it, or as everyone else does
::
++  tell-all
  |=  [pal=? old=station new=station u=update]
  ^-  (list card)
  =/  to=(list path)
    %+  murn  ~(val by sup.bowl)
    |=  [who=ship =path]
    ?.  &(?=([%v5 %station @ ~] path) =(pal (~(has in mutual) who)))  ~
    `path
  ?~  to  ~
  =/  see  |=(l=level (may pal l))
  =/  had  |=(id=@ud =/(t (~(get by tracks.old) id) &(?=(^ t) (see level.u.t))))
  =/  has  |=(id=@ud =/(t (~(get by tracks.new) id) &(?=(^ t) (see level.u.t))))
  =/  v=(unit update)
    ?-    -.u
        %init      ~
        %track     ?:((has id.track.u) `u ?:((had id.track.u) `[%gone id.track.u] ~))
        %gone      ?:((had id.u) `u ~)
        %comment    ?:((has id.u) `u ~)
        %uncomment  ?:((has id.u) `u ~)
        %like       ?:((has id.u) `u ~)
        %plays      ?:((has id.u) `u ~)
        %unlist
      =/  p  (~(get by lists.old) id.u)
      ?:(&(?=(^ p) (see level.u.p)) `u ~)
    ::
        %list
      ?:  (see level.playlist.u)  `[%list (trim pal playlist.u)]
      =/  p  (~(get by lists.old) id.playlist.u)
      ?:(&(?=(^ p) (see level.u.p)) `[%unlist id.playlist.u] ~)
    ==
  ?~  v  ~
  [%give %fact to %shortwave-update !>(`update`u.v)]~
::  +may: is this level enough for a mutual pal, or for any other ship?
::
++  may
  |=  [pal=? =level]
  ^-  ?
  ?|  ?=(?(%urbit %public) level)
      &(pal ?=(%pals level))
  ==
::  +trim: a playlist without what they may not have.  another ship's pals
::  aren't ours, so songs it keeps to its pals stop with us
::
++  trim
  |=  [pal=? p=playlist]
  ^-  playlist
  =-  p(items -)
  %+  skim  items.p
  |=(i=item (may &(pal =(our.bowl who.i)) level.track.i))
::  +view: our station as one ship may see it
::
++  view
  |=  who=ship
  ^-  station
  =/  pal=?  (~(has in mutual) who)
  =|  s=station
  =/  ts  ~(val by mine)
  =/  ls  ~(val by lists)
  |-  ^-  station
  ?^  ts
    =?  tracks.s  (may pal level.i.ts)  (~(put by tracks.s) id.i.ts i.ts)
    $(ts t.ts)
  ?~  ls  s
  =?  lists.s  (may pal level.i.ls)
    (~(put by lists.s) id.i.ls (trim pal i.ls))
  $(ls t.ls)
::  +regard: our pals may have changed.  whoever did starts over with what
::  they may see now
::
++  regard
  ^-  (quip card state-6)
  =/  now=(set ship)  mutuals
  =/  odd=(set ship)  (~(uni in (~(dif in now) mutual)) (~(dif in mutual) now))
  =.  mutual  now
  =/  ps  pals
  =/  lost=(list ship)
    %+  murn  ~(val by (malt (turn ~(tap by wex.bowl) |=([[=wire =ship =term] *] [wire [wire ship]]))))
    |=  [=wire =ship]
    ?.(&(?=([%hail @ ~] wire) !(~(has in ps) ship)) ~ `ship)
  =.  found
    (~(gas by *(map ship @ud)) (skim ~(tap by found) |=([p=ship *] (~(has in ps) p))))
  :_  state
  ;:  weld
    ^-  (list card)
    %+  murn  ~(val by sup.bowl)
    |=  [who=ship =path]
    ^-  (unit card)
    ?.  (~(has in odd) who)  ~
    ?+    path  ~
        [%v5 %station @ ~]
      `[%give %fact ~[path] %shortwave-update !>(`update`[%init (view who)])]
        [%v1 %hello @ ~]
      `[%give %fact ~[path] %shortwave-hello !>(~(wyt by tracks:(view who)))]
    ==
  ::
    ^-  (list card)
    (turn lost |=(p=ship [%pass /hail/(scot %p p) %agent [p dap.bowl] %leave ~]))
  ::
    hails
    ~[ui-people]
  ==
::  +hails: ask the pals we aren't yet asking if they have %shortwave
::
++  hails
  ^-  (list card)
  %+  murn  ~(tap in pals)
  |=  p=ship
  ^-  (unit card)
  =/  =wire  /hail/(scot %p p)
  ?:  |(=(our.bowl p) (~(has by wex.bowl) [wire p dap.bowl]))  ~
  `[%pass wire %agent [p dap.bowl] %watch /v1/hello/(scot %p our.bowl)]
++  pals-on  .^(? %gu /(scot %p our.bowl)/pals/(scot %da now.bowl)/$)
++  mutuals
  ^-  (set ship)
  ?.  pals-on  ~
  =/  bas=path  /(scot %p our.bowl)/pals/(scot %da now.bowl)
  =/  r  (mule |.(.^((set ship) %gx (weld bas /mutuals/noun))))
  ?:(?=(%| -.r) ~ p.r)
::  +pals-watch: hear about changes, unless we already do.  without %pals
::  the request waits until it's installed
::
++  pals-watch
  ^-  (list card)
  %+  murn  `(list term)`~[%targets %leeches]
  |=  t=term
  ^-  (unit card)
  ?:  (~(has by wex.bowl) [/pals/[t] our.bowl %pals])  ~
  `[%pass /pals/[t] %agent [our.bowl %pals] %watch /[t]]
::  +settle: make everything agree after a change.  a playlist's
::  songs match what their hosts have
::
++  settle
  ^-  (quip card state-6)
  =|  out=(list card)
  =/  ls=(list playlist)  ~(val by lists)
  |-  ^-  (quip card state-6)
  ?~  ls  [out state]
  =/  new=(list item)  (murn items.i.ls fresh)
  ?:  =(new items.i.ls)  $(ls t.ls)
  =^  cards  state  (spread %list i.ls(items new))
  $(ls t.ls, out (weld out cards))
::  +fresh: a song as its host has it now.  ~ if they took it down; as it
::  was if we haven't heard from them
::
++  fresh
  |=  i=item
  ^-  (unit item)
  =/  ts=(unit tracks)
    ?:  =(our.bowl who.i)  `mine
    =/  s  (~(get by subs) who.i)
    ?.  &(?=(^ s) ?=(%live status.u.s))  ~
    `tracks.u.s
  ?~  ts  `i
  =/  t  (~(get by u.ts) id.track.i)
  ?~(t ~ `i(track (slim u.t)))
++  slim
  |=  t=track
  ^-  track
  t(about '', plays 0, likes ~, comments ~)
::  +needed: do we have songs of theirs in a playlist?
::
++  needed
  |=  who=ship
  ^-  ?
  (lien ~(val by lists) |=(p=playlist (lien items.p |=(i=item =(who who.i)))))
::  +seek: a song, wherever we've come across it.  someone else's playlist
::  can't tell us that its host lets the web have it
::
++  seek
  |=  [who=ship id=@ud]
  ^-  (unit item)
  =/  t=(unit track)
    ?:  =(our.bowl who)  (~(get by mine) id)
    =/  s  (~(get by subs) who)
    ?~(s ~ (~(get by tracks.u.s) id))
  ?^  t  `[who (slim u.t)]
  =/  is=(list item)
    %-  zing
    ^-  (list (list item))
    %+  turn
      `(list playlist)`(zing `(list (list playlist))`(turn ~(val by subs) |=(s=sub ~(val by lists.s))))
    |=(p=playlist items.p)
  |-  ^-  (unit item)
  ?~  is  ~
  ?:  &(=(who who.i.is) =(id id.track.i.is))
    `[who (slim track.i.is(level %urbit))]
  $(is t.is)
::  +keep: stay tuned to a ship we have songs from
::
++  keep
  |=  who=ship
  ^-  (quip card state-6)
  ?:  |(=(our.bowl who) (~(has by subs) who))  `state
  =/  s=sub  [| %wait ~ ~]
  :_  state(subs (~(put by subs) who s))
  ~[(watch who) (ui-sub who s)]
::  +take: someone (or us) did something to one of our tracks
::
++  take
  |=  [who=ship act=action]
  ^-  (quip card state-6)
  ?<  (~(has in blocked) who)
  =/  t  (~(got by mine) id.act)
  ?>  |(=(our.bowl who) (may (~(has in mutual) who) level.t))
  =*  d  deed.act
  ?-    -.d
      %like
    ?:  =(on.d (~(has in likes.t) who))  `state
    =/  new=?  &(on.d !(~(has ju liked) id.t who))
    =?  liked  new  (~(put ju liked) id.t who)
    =^  cards  state  (spread %like id.t who on.d)
    [?.(new cards (weld cards (tell our.bowl who t ' liked ' ''))) state]
  ::
      %heard
    ?:  |(=(our.bowl who) (~(has ju heard) id.t who))  `state
    =.  heard  (~(put ju heard) id.t who)
    (spread %plays id.t ~(wyt in (~(get ju heard) id.t)))
  ::
      %uncomment
    =/  c  (skim comments.t |=(c=comment =(id.c cid.d)))
    ?~  c  `state
    ?>  |(=(our.bowl who) =(who who.i.c))
    (spread %uncomment id.t cid.d)
  ::
      %comment
    ?>  &(!=('' text.d) (lte (met 3 text.d) 1.000))
    ?>  (lth (lent comments.t) max-comments)
    ::  answering a reply answers its thread
    ::
    =/  up=(unit comment)
      ?~  re.d  ~
      =/  c  (snag 0 (skim comments.t |=(c=comment =(id.c u.re.d))))
      ?~  re.c  `c
      `(snag 0 (skim comments.t |=(x=comment =(id.x u.re.c))))
    =/  c=comment
      ?~  up  [next who now.bowl (min pos.d ms.t) text.d ~]
      [next who now.bowl pos.u.up text.d `id.u.up]
    =.  next  +(next)
    =^  cards  state  (spread %comment id.t c)
    =/  what  ?:(&(?=(^ up) =(our.bowl who.u.up)) ' replied to you on ' ' commented on ')
    [(weld cards (tell our.bowl who t what text.d)) state]
  ==
::  +told: did someone answer us, on a track that isn't ours?
::
++  told
  |=  [host=ship ts=tracks id=@ud c=comment]
  ^-  (list card)
  =/  t  (~(get by ts) id)
  ?:  |(?=(~ t) ?=(~ re.c))  ~
  ?.  (lien comments.u.t |=(x=comment &(=(id.x u.re.c) =(our.bowl who.x))))  ~
  (tell host who.c u.t ' replied to you on ' text.c)
::  +tell: a notification: a like or comment on our track, or an answer to
::  ours.  it opens the track
::
++  tell
  |=  [host=ship who=ship t=track what=@t text=@t]
  ^-  (list card)
  ?:  =(our.bowl who)  ~
  ?.  .^(? %gu /(scot %p our.bowl)/hark/(scot %da now.bowl)/$)  ~
  =/  act=hark-action-1
    :*  %new-yarn  &  &
        [~ ~ q.byk.bowl /track/(scot %ud id.t)]
        ?:  =('' text)  ~[[%ship who] what [%emph title.t]]
        ~[[%ship who] what [%emph title.t] ': ' text]
        /apps/shortwave/(scot %p host)/[slug.t]
        ~
    ==
  [%pass /hark %agent [our.bowl %hark] %poke %hark-action-1 !>(act)]~
::
++  watch
  |=  who=ship
  ^-  card
  [%pass /tune/(scot %p who) %agent [who dap.bowl] %watch /v5/station/(scot %p our.bowl)]
++  leave
  |=  who=ship
  ^-  card
  [%pass /tune/(scot %p who) %agent [who dap.bowl] %leave ~]
::  +later: ask again on the hour.  a ship may refuse us only because it
::  hasn't updated yet.  timers for one hour coincide, so they can't pile up
::
++  later
  |=  who=ship
  ^-  card
  =/  gap=@dr  ~h1
  =/  at=@da  (mul gap +((div now.bowl gap)))
  [%pass /again/(scot %p who) %arvo %b %wait at]
::  +retry: ask those who refused us
::
++  retry
  |=  who=(list ship)
  ^-  (quip card state-6)
  =|  out=(list card)
  |-  ^-  (quip card state-6)
  ?~  who  [out state]
  =/  s  (~(get by subs) i.who)
  ?.  &(?=(^ s) ?=(%nope status.u.s))  $(who t.who)
  =.  subs  (~(put by subs) i.who u.s(status %wait))
  $(who t.who, out [(watch i.who) out])
::  +tune: follow a ship, or have a look at one.  only the latest look
::  is kept
::
++  tune
  |=  [who=ship follow=?]
  ^-  (quip card state-6)
  =/  drop=(list ship)
    %+  murn  ~(tap by subs)
    |=([s=ship =sub] ?:(|(follow.sub =(s who) (needed s)) ~ `s))
  =/  old  (~(get by subs) who)
  =/  new=sub  ?~(old [follow %wait ~ ~] u.old(follow |(follow follow.u.old)))
  =/  ask=?  |(?=(~ old) ?=(%nope status.new))
  =?  status.new  ask  %wait
  =.  subs
    %-  ~(put by (~(gas by *(map ship sub)) (skip ~(tap by subs) |=([s=ship *] (lien drop |=(d=ship =(d s)))))))
    [who new]
  :_  state
  ;:  weld
    (turn drop leave)
    (turn drop ui-off)
    ?.(ask ~ [(watch who)]~)
    [(ui-sub who new)]~
  ==
::
::  http
::
++  handle
  |=  [eyre-id=@ta req=inbound-request:eyre]
  ^-  (quip card state-6)
  =/  give  (cury give-simple-payload:app:server eyre-id)
  =/  code  |=(n=@ud `(list card)`(give [[n ~] ~]))
  =/  full=(list @t)  site:(parse-request-line:server url.request.req)
  ?:  ?=([%shortwave *] full)  (public eyre-id req t.full)
  =/  site=(list @t)  ?.(?=([%apps %shortwave *] full) ~ t.t.full)
  ?.  authenticated.req
    ?:  ?=([%api *] site)  [(code 403) state]
    =/  to  (outside site)
    ?^  to  [(give (hop u.to)) state]
    [(give (login-redirect:gen:server request.req)) state]
  =/  jon=json
    ?~  body.request.req  ~
    (fall (de:json:html q.u.body.request.req) ~)
  =/  post=?  ?=(%'POST' method.request.req)
  ?:  &(post (foreign header-list.request.req))  [(code 403) state]
  ::  the page finds its own way from its address
  ::
  ?:  ?&  ?=([@ *] site)
          ?|  ?=(?(%share %people %edit %edit-list) i.site)
              ?=(^ (slaw %p i.site))
      ==  ==
    =/  to  (moved site)
    [(give ?~(to page (hop u.to))) state]
  ?+    site  [(give not-found:gen:server) state]
      ~             [(give page) state]
      [%app ~]      [(give (ok 'text/javascript' /web/app/js)) state]
      [%s3 ~]       [(give (ok 'text/javascript' /web/s3/js)) state]
      [%audio ~]    [(give (ok 'text/javascript' /web/audio/js)) state]
      [%sigil ~]    [(give (ok 'text/javascript' /web/sigil/js)) state]
      [%style ~]    [(give (ok 'text/css' /web/style/css)) state]
      [%icon ~]     [(give (ok 'image/png' /web/icon/png)) state]
      [%api %state ~]  [(give (json-response:gen:server state-json)) state]
      [%api %search ~]
    =/  q  (~(get by (~(gas by *(map @t @t)) args:(parse-request-line:server url.request.req))) 'q')
    [(give (json-response:gen:server (search-json (fall q '')))) state]
  ::
      [%api %act ~]
    ?.  post  [(code 405) state]
    =/  res  (act jon)
    ?~  res  [(code 400) state]
    =.  state  +.u.res
    =^  cards  state  settle
    ::  if it made something, this is its id
    ::
    =/  made  (frond:enjs:format %id (numb:enjs:format (dec next)))
    [:(weld -.u.res cards (give (json-response:gen:server made))) state]
  ::
      [%api %delete ~]
    ?.  post  [(code 405) state]
    =/  url  (str jon 'url')
    ?.  (our-bucket url)  [(code 403) state]
    :_  state
    :_  ~
    :*  %pass  /s3/[eyre-id]  %arvo  %i
        %request  [%'DELETE' (keep-escapes url) ~ ~]  *outbound-config:iris
    ==
  ==
::
::  +outside: the public page for a link to one of our own things, so that
::  one link does for our listeners and for the web
::
++  outside
  |=  site=(list @t)
  ^-  (unit @t)
  =/  us  (scot %p our.bowl)
  ?+    site  ~
      [@ @ ~]
    ?.  =(us i.site)  ~
    =/  id  (called names i.t.site)
    ?.  &(?=(^ id) (shown u.id))  ~
    `(cat 3 '/shortwave/' slug:(~(got by mine) u.id))
  ::
      [@ %list @ ~]
    ?.  =(us i.site)  ~
    =/  id  (called list-names i.t.t.site)
    ?.  &(?=(^ id) (shown-list u.id))  ~
    `(cat 3 '/shortwave/list/' slug:(~(got by lists) u.id))
  ==
::  +search-json: songs with all these words in their title or artist, for
::  vantage's search.  accents and case don't matter, as in links
::
++  search-json
  |=  q=@t
  ^-  json
  =/  said=(unit (list tape))
    (rush (crip (slugify q)) (more hep (plus ;~(less hep prn))))
  =/  words=(list tape)  ?~(said ~ u.said)
  ?~  words  [%a ~]
  =/  known=(list [who=ship =tracks])
    [[our.bowl mine] (turn ~(tap by subs) |=([who=ship s=sub] [who tracks.s]))]
  =/  all=(list [who=ship t=track])
    %-  zing
    ^-  (list (list [who=ship t=track]))
    %+  turn  known
    |=  [who=ship ts=tracks]
    (turn ~(val by ts) |=(t=track [who t]))
  =/  hits
    %+  skim  all
    |=  [who=ship t=track]
    =/  hay=tape  (weld (trip slug.t) ['-' (slugify artist.t)])
    (levy `(list tape)`words |=(w=tape ?=(^ (find w hay))))
  :-  %a
  %+  turn  (scag 8 (sort hits |=([a=[ship t=track] b=[ship t=track]] (gth at.t.a at.t.b))))
  |=  [who=ship t=track]
  %-  pairs:enjs:format
  :~  title+s+title.t
      sub+s+?:(=('' artist.t) (scot %p who) (rap 3 artist.t ' · ' (scot %p who) ~))
      url+s+(rap 3 '/apps/shortwave/' (scot %p who) '/' ?:(=('' slug.t) (crip (a-co:co id.t)) slug.t) ~)
  ==
::
::  +moved: where an old link to one of our own things leads now
::
++  moved
  |=  site=(list @t)
  ^-  (unit @t)
  =/  us  (scot %p our.bowl)
  ?+    site  ~
      [@ @ ~]
    ?.  =(us i.site)  ~
    =/  id  (called names i.t.site)
    ?~  id  ~
    =/  t  (~(get by mine) u.id)
    ?:  |(?=(~ t) =(slug.u.t i.t.site))  ~
    `(rap 3 '/apps/shortwave/' us '/' slug.u.t ~)
  ::
      [@ %list @ ~]
    ?.  =(us i.site)  ~
    =/  id  (called list-names i.t.t.site)
    ?~  id  ~
    =/  p  (~(get by lists) u.id)
    ?:  |(?=(~ p) =(slug.u.p i.t.t.site))  ~
    `(rap 3 '/apps/shortwave/' us '/list/' slug.u.p ~)
  ==
++  hop
  |=  to=@t
  ^-  simple-payload:http
  [[302 ~[['location' (crip (en-loc (trip to)))] ['cache-control' 'no-store']]] ~]
::  +en-loc: percent-encode what isn't ascii
::
++  en-loc
  |=  t=tape
  ^-  tape
  %-  zing
  %+  turn  t
  |=(c=@tD ^-(tape ?:((lth c 128) ~[c] (en-urlt:html ~[c]))))
::
::  +foreign: did some other site's page send this?  hosted ships are often
::  neighbours on one domain, so being on the same site isn't enough
::
++  foreign
  |=  hed=header-list:http
  ^-  ?
  =/  sfs  (get-header:http 'sec-fetch-site' hed)
  ?^  sfs  !=('same-origin' u.sfs)
  =/  org  (get-header:http 'origin' hed)
  ?~  org  |
  =/  host  (get-header:http 'host' hed)
  ?~  host  &
  ?&  !=(u.org (cat 3 'http://' u.host))
      !=(u.org (cat 3 'https://' u.host))
  ==
::
::  the public pages
::
++  public
  |=  [eyre-id=@ta req=inbound-request:eyre site=(list @t)]
  ^-  (quip card state-6)
  =/  give  (cury give-simple-payload:app:server eyre-id)
  =/  code  |=(n=@ud `(list card)`(give [[n ~] ~]))
  =/  gone=simple-payload:http
    [[404 ['content-type' 'text/plain'] ~] `(as-octs:mimes:html 'Nothing on this frequency.')]
  =?  site  ?=([%$ ~] site)  ~
  ?:  ?=(%'POST' method.request.req)
    ?.  ?=([%api %act ~] site)  [(code 404) state]
    ?:  |((foreign header-list.request.req) (guest src.bowl))  [(code 403) state]
    =/  j=json
      ?~  body.request.req  ~
      (fall (de:json:html q.u.body.request.req) ~)
    =/  id  (num j 'id')
    =/  d  (parse-deed j)
    ?:  |(?=(~ id) ?=(~ d))  [(code 400) state]
    ?.  (shown u.id)  [(code 404) state]
    ::  +take crashes on what isn't allowed
    ::
    =/  r  (mule |.((take src.bowl u.id u.d)))
    ?:  ?=(%| -.r)  [(code 403) state]
    [(weld -.p.r (code 204)) +.p.r]
  ::  sites that preview links ask for the headers first
  ::
  ?.  ?=(?(%'GET' %'HEAD') method.request.req)  [(code 405) state]
  :_  state
  %-  give
  ?+    site  gone
      ~                ?.(front gone (public-page %all ~))
      [%app ~]         (ok 'text/javascript' /web/app/js)
      [%s3 ~]          (ok 'text/javascript' /web/s3/js)
      [%audio ~]       (ok 'text/javascript' /web/audio/js)
      [%sigil ~]       (ok 'text/javascript' /web/sigil/js)
      [%style ~]       (ok 'text/css' /web/style/css)
      [%icon ~]        (ok 'image/png' /web/icon/png)
      [%signed-in ~]   (ok 'text/html' /web/signed-in/html)
      [%signed ~]      (ok 'text/javascript' /web/signed/js)
      [%api %state ~]  ?.(front gone (public-state %all ~))
      [%api %state @ ~]
    =/  id  (called names i.t.t.site)
    ?.(&(?=(^ id) (shown u.id)) gone (public-state %track u.id))
  ::
      [%api %state %list @ ~]
    =/  id  (called list-names i.t.t.t.site)
    ?.(&(?=(^ id) (shown-list u.id)) gone (public-state %list u.id))
  ::
      [%list @ ~]
    =/  id  (called list-names i.t.site)
    ?.  &(?=(^ id) (shown-list u.id))  gone
    =/  slug  slug:(~(got by lists) u.id)
    ?.(=(slug i.t.site) (hop (cat 3 '/shortwave/list/' slug)) (public-page %list u.id))
  ::
      [@ ~]
    =/  id  (called names i.site)
    ?.  &(?=(^ id) (shown u.id))  gone
    =/  slug  slug:(~(got by mine) u.id)
    ?.(=(slug i.site) (hop (cat 3 '/shortwave/' slug)) (public-page %track u.id))
  ==
::  +shown: is this track on the web?
::
++  shown
  |=  id=@ud
  ^-  ?
  =/  t  (~(get by mine) id)
  &(?=(^ t) ?=(%public level.u.t))
++  shown-list
  |=  id=@ud
  ^-  ?
  =/  p  (~(get by lists) id)
  &(?=(^ p) ?=(%public level.u.p))
+$  what  $%([%all ~] [%track id=@ud] [%list id=@ud])
::  +public-list: a playlist without the songs whose hosts keep them off
::  the web
::
++  public-list
  |=  p=playlist
  ^-  json
  =/  ok  (skim items.p |=(i=item ?=(%public level.track.i)))
  =/  o  (list-json p(items ok))
  ?>  ?=(%o -.o)
  o(p (~(put by p.o) 'hidden' (numb:enjs:format (^sub (lent items.p) (lent ok)))))
::  +guest: a made-up identity eyre gives visitors who aren't logged in: our
::  scrambled name in the low bytes, random above (from %guestbook)
::
++  guest
  |=  who=@p
  ^-  ?
  =/  tag  (end 3^8 (fein:ob our.bowl))
  ?&  !=(who our.bowl)
      (gth (met 4 who) 4)
      =((end [3 (met 3 tag)] who) tag)
  ==
::  +public-state: what a visitor may know.  one track alone never hints at
::  the others, and likes are a number, not a list of ships
::
++  public-state
  |=  w=what
  ^-  simple-payload:http
  =/  ps=(list playlist)
    ?:  |(front ?=(%all -.w))
      (skim ~(val by lists) |=(p=playlist ?=(%public level.p)))
    ?:  ?=(%track -.w)  ~
    ~[(~(got by lists) id.w)]
  =/  ts=(list track)
    ?:  |(front ?=(%all -.w))
      (skim ~(val by mine) |=(t=track ?=(%public level.t)))
    ?:  ?=(%track -.w)  ~[(~(got by mine) id.w)]
    %+  murn  items:(~(got by lists) id.w)
    |=  i=item
    ?.  &(=(our.bowl who.i) (shown id.track.i))  ~
    (~(get by mine) id.track.i)
  =/  me=(unit @p)  ?:((guest src.bowl) ~ `src.bowl)
  =,  enjs:format
  =/  j=json
    %-  pairs
    :~  host+s+(scot %p our.bowl)
        me+?~(me ~ s+(scot %p u.me))
        station+b+front
        lists+a+(turn ps public-list)
        :-  %tracks
        :-  %a
        %+  turn  ts
        |=  t=track
        =/  n  ~(wyt in likes.t)
        =/  mine  ?~(me ~ (~(int in likes.t) (silt ~[u.me])))
        =/  o  (track-json t(likes mine))
        ?>  ?=(%o -.o)
        o(p (~(put by p.o) 'nlikes' (numb n)))
    ==
  =/  p  (json-response:gen:server j)
  p(headers.response-header [['cache-control' 'no-store'] headers.response-header.p])
::  +public-page: the same app in its visitor's form.  the tags are for link
::  previews
::
++  public-page
  |=  w=what
  ^-  simple-payload:http
  =/  t=(unit track)     ?.(?=(%track -.w) ~ (~(get by mine) id.w))
  =/  l=(unit playlist)  ?.(?=(%list -.w) ~ (~(get by lists) id.w))
  =/  who=tape  (cite:title our.bowl)
  =/  name=tape
    ?^  l  (trip title.u.l)
    ?~  t  "{who} on Shortwave"
    ?:  =('' artist.u.t)  (trip title.u.t)
    "{(trip title.u.t)} by {(trip artist.u.t)}"
  =/  about=tape
    ?^  l
      ?:  =('' about.u.l)  "Playlist by {who} on Shortwave"
      (tufa (scag 200 (tuba (trip about.u.l))))
    ?~  t  "Music from {who}"
    ?:  =('' about.u.t)  "{who} on Shortwave"
    (tufa (scag 200 (tuba (trip about.u.t))))
  =/  art=tape
    ?^  l
      ?:  !=('' art.u.l)  (trip art.u.l)
      =/  is  (skim items.u.l |=(i=item &(!=('' art.track.i) ?=(%public level.track.i))))
      ?~(is "" (trip art.track.i.is))
    ?~(t "" (trip art.u.t))
  =/  m=manx
    ;html(lang "en")
      ;head
        ;meta(charset "utf-8");
        ;meta(name "viewport", content "width=device-width, initial-scale=1, viewport-fit=cover");
        ;title:"{name}"
        ;meta(property "og:site_name", content "Shortwave");
        ;meta(property "og:type", content "{?^(l "music.playlist" ?~(t "website" "music.song"))}");
        ;meta(property "og:title", content "{name}");
        ;meta(property "og:description", content "{about}");
        ;*  ?~  art  ~
            ;=  ;meta(property "og:image", content "{art}");
            ==
        ;*  ?~  t  ~
            ;=  ;meta(property "og:audio", content "{(trip audio.u.t)}");
                ;meta(property "og:audio:type", content "{(trip type.u.t)}");
            ==
        ;link(rel "icon", type "image/png", href "/shortwave/icon.png");
        ;link(rel "stylesheet", href "/shortwave/style.css");
      ==
      ;body(data-web "1")
        ;header#set;
        ;main#view;
        ;footer#deck(hidden "");
        ;div#toasts(role "status");
        ;script(src "/shortwave/sigil.js");
        ;script(src "/shortwave/s3.js");
        ;script(src "/shortwave/audio.js");
        ;script(src "/shortwave/app.js");
      ==
    ==
  =/  p  page
  p(data `(as-octs:mimes:html (crip (weld "<!doctype html>" (en-xml:html m)))))
::
++  ok
  |=  [type=@t =path]
  ^-  simple-payload:http
  [[200 ~[['content-type' type] ['cache-control' 'no-cache']]] `(web path)]
::  +page: titles and comments come from other ships, so only our own
::  scripts may run
::
++  page
  ^-  simple-payload:http
  =/  csp=@t
    %+  rap  3
    :~  'default-src \'self\'; script-src \'self\'; style-src \'self\' \'unsafe-inline\'; '
        'img-src * data: blob:; media-src * blob:; connect-src *; object-src \'none\'; base-uri \'none\''
    ==
  :_  `(web /web/index/html)
  :-  200
  :~  ['content-type' 'text/html']
      ['cache-control' 'no-cache']
      ['content-security-policy' csp]
      ['referrer-policy' 'no-referrer']
  ==
++  web
  |=  =path
  ^-  octs
  (as-octs:mimes:html .^(@t %cx (weld /(scot %p our.bowl)/[q.byk.bowl]/(scot %da now.bowl) path)))
::
::  +act: what the page asks for.  ~ if it makes no sense
::
++  act
  |=  j=json
  ^-  (unit (quip card state-6))
  =/  do  (str j 'do')
  =/  who=(unit ship)  (slaw %p (str j 'ship'))
  =/  id  (num j 'id')
  ?+    do  ~
      %share
    =/  t  (parse-track j)
    ?~  t  ~
    =.  id.u.t  next
    =.  files  (~(put by files) next (parse-files j))
    =.  next  +(next)
    `(spread %track u.t)
  ::
      %edit
    ?~  id  ~
    =/  t  (~(get by mine) u.id)
    ?~  t  ~
    =/  n
      %=  u.t
        title   (str j 'title')
        artist  (str j 'artist')
        about   (str j 'about')
        art     (str j 'art')
      ==
    ?.  (sane n)  ~
    =.  files  (~(put by files) u.id (parse-files j))
    `(spread %track n)
  ::
      %delete
    ?~  id  ~
    ?.  (~(has by mine) u.id)  ~
    =.  files  (~(del by files) u.id)
    =.  heard  (~(del by heard) u.id)
    =.  liked  (~(del by liked) u.id)
    `(spread %gone u.id)
  ::
  ::  who may have it
  ::
      %level
    =/  l  (lev j)
    ?:  |(?=(~ id) ?=(~ l))  ~
    =/  t  (~(get by mine) u.id)
    ?~  t  ~
    `(spread %track u.t(level u.l))
  ::
      %level-all
    =/  l  (lev j)
    ?~  l  ~
    `(raise (turn ~(val by mine) |=(t=track id.t)) u.l |)
  ::
  ::  .on: bring our songs in it up to the same level.  otherwise they keep
  ::  their own, and listeners see the ones they may
  ::
      %list-level
    =/  l  (lev j)
    ?:  |(?=(~ id) ?=(~ l))  ~
    =/  p  (~(get by lists) u.id)
    ?~  p  ~
    =/  ours=(list @ud)
      ?.  (yes j)  ~
      (murn items.u.p |=(i=item ?.(=(our.bowl who.i) ~ `id.track.i)))
    =^  cards  state  (raise ours u.l &)
    =^  more   state  (spread %list u.p(level u.l))
    `[(weld cards more) state]
  ::
      %list-make
    =/  p=playlist  [next (str j 'title') (str j 'about') '' now.bowl (fall (lev j) %urbit) '' ~]
    ?.  (sane-list p)  ~
    =.  next  +(next)
    `(spread %list p)
  ::
      %list-edit
    ?~  id  ~
    =/  p  (~(get by lists) u.id)
    ?~  p  ~
    =/  n  u.p(title (str j 'title'), about (str j 'about'), art (str j 'art'))
    ?.  (sane-list n)  ~
    =.  files  (~(put by files) u.id (parse-files j))
    `(spread %list n)
  ::
      %list-delete
    ?~  id  ~
    ?.  (~(has by lists) u.id)  ~
    =.  files  (~(del by files) u.id)
    `(spread %unlist u.id)
  ::
      %list-add
    =/  l  (num j 'list')
    ?:  |(?=(~ id) ?=(~ who) ?=(~ l))  ~
    =/  p  (~(get by lists) u.l)
    =/  i  (seek u.who u.id)
    ?:  |(?=(~ p) ?=(~ i))  ~
    ?:  (lien items.u.p |=(x=item &(=(u.who who.x) =(u.id id.track.x))))
      `[~ state]
    ?:  (gte (lent items.u.p) max-items)  ~
    =^  cards  state  (keep u.who)
    =^  more   state  (spread %list u.p(items (snoc items.u.p u.i)))
    `[(weld cards more) state]
  ::
  ::  put its songs in this order, leaving out any not named
  ::
      %list-set
    ?~  id  ~
    =/  p  (~(get by lists) u.id)
    =/  v  (get j 'items')
    ?.  &(?=(^ p) ?=([~ %a *] v))  ~
    =/  new=(list item)
      %+  murn  p.u.v
      |=  k=json
      =/  w  (slaw %p (str k 'ship'))
      =/  n  (num k 'id')
      =/  is  (skim items.u.p |=(x=item &(=(w `who.x) =(n `id.track.x))))
      ?~(is ~ `i.is)
    ?:  (gth (lent new) (lent items.u.p))  ~
    `(spread %list u.p(items new))
  ::
      %station
    =.  front  (yes j)
    `[~[ui-web] state]
  ::
      ?(%follow %peek)
    ?~  who  ~
    ?:  =(our.bowl u.who)  ~
    `(tune u.who ?=(%follow do))
  ::
      %unfollow
    ?~  who  ~
    =/  s  (~(get by subs) u.who)
    ?~  s  `[~ state]
    ::  their songs in our playlists still need them
    ::
    ?:  (needed u.who)
      =.  follow.u.s  |
      `[~[(ui-sub u.who u.s)] state(subs (~(put by subs) u.who u.s))]
    =.  subs  (~(del by subs) u.who)
    `[~[(leave u.who) (ui-off u.who)] state]
  ::
      %block
    ?~  who  ~
    ?:  =(our.bowl u.who)  ~
    =.  blocked  (~(put in blocked) u.who)
    `[~[[%give %kick ~[/v5/station/(scot %p u.who) /v1/hello/(scot %p u.who)] who] ui-blocked] state]
  ::
      %unblock
    ?~  who  ~
    =.  blocked  (~(del in blocked) u.who)
    `[~[ui-blocked] state]
  ::
      ?(%comment %uncomment %like %heard)
    ?:  |(?=(~ who) ?=(~ id))  ~
    =/  d  (parse-deed j)
    ?~  d  ~
    ?.  =(our.bowl u.who)
      =/  =cage  [%shortwave-action !>(`action`[u.id u.d])]
      `[[%pass /act/(scot %p u.who) %agent [u.who dap.bowl] %poke cage]~ state]
    ?.  (~(has by mine) u.id)  ~
    `(take our.bowl u.id u.d)
  ==
::  +raise: set the level of many tracks; .up: never lower one
::
++  raise
  |=  [ids=(list @ud) =level up=?]
  ^-  (quip card state-6)
  =/  rank
    |=  l=^level
    ?-(l %private 0, %pals 1, %urbit 2, %public 3)
  =|  out=(list card)
  |-  ^-  (quip card state-6)
  ?~  ids  [out state]
  =/  t  (~(get by mine) i.ids)
  ?:  |(?=(~ t) =(level level.u.t) &(up (gth (rank level.u.t) (rank level))))
    $(ids t.ids)
  =^  cards  state  (spread %track u.t(level level))
  $(ids t.ids, out (weld out cards))
::
++  get
  |=  [j=json k=@t]
  ^-  (unit json)
  ?.(?=([%o *] j) ~ (~(get by p.j) k))
++  str
  |=  [j=json k=@t]
  ^-  @t
  =/  v  (get j k)
  ?.(?=([~ %s *] v) '' p.u.v)
++  num
  |=  [j=json k=@t]
  ^-  (unit @ud)
  =/  v  (get j k)
  ?.(?=([~ %n *] v) ~ (rush p.u.v dem))
++  lev
  |=  j=json
  ^-  (unit level)
  =/  l  (str j 'level')
  ?.(?=(level l) ~ `l)
++  yes  |=(j=json =([~ %b &] (get j 'on')))
++  parse-deed
  |=  j=json
  ^-  (unit deed)
  =/  do  (str j 'do')
  ?+    do  ~
      %heard      `[%heard ~]
      %like       `[%like (yes j)]
      %uncomment  (bind (num j 'cid') |=(n=@ud [%uncomment n]))
      %comment
    =/  text  (str j 'text')
    ?:  |(=('' text) (gth (met 3 text) 1.000))  ~
    `[%comment (fall (num j 'pos') 0) text (num j 're')]
  ==
++  parse-files
  |=  j=json
  ^-  (list file)
  =/  v  (get j 'files')
  ?.  ?=([~ %a *] v)  ~
  (turn p.u.v |=(f=json [(str f 'bucket') (str f 'key')]))
++  parse-track
  |=  j=json
  ^-  (unit track)
  =/  t=track
    :*  0
        (str j 'title')
        (str j 'artist')
        (str j 'about')
        (str j 'audio')
        (str j 'art')
        (str j 'type')
        (fall (num j 'size') 0)
        (fall (num j 'ms') 0)
        (str j 'peaks')
        now.bowl
        0
        ~
        ~
        (fall (lev j) %urbit)
        ''
    ==
  ?.(&((sane t) !=('' audio.t)) ~ `t)
++  sane-list
  |=  p=playlist
  ^-  ?
  ?&  !=('' title.p)
      (lte (met 3 title.p) 300)
      (lte (met 3 about.p) 5.000)
      (lte (met 3 art.p) 2.000)
  ==
++  sane
  |=  t=track
  ^-  ?
  ?&  !=('' title.t)
      (lte (met 3 title.t) 300)
      (lte (met 3 artist.t) 300)
      (lte (met 3 about.t) 5.000)
      (lte (met 3 audio.t) 2.000)
      (lte (met 3 art.t) 2.000)
      (lte (met 3 type.t) 100)
      (lte (met 3 peaks.t) 4.000)
  ==
::
::  s3 (both from %vantage)
::
::  +keep-escapes: the runtime decodes a url's %xx and sends them bare,
::  which spoils the signature; escape the % itself
::
++  keep-escapes
  |=  url=@t
  ^-  @t
  (rap 3 (turn (rip 3 url) |=(c=@ ?:(=('%' c) '%25' c))))
::  +our-bucket: is this url on the s3 endpoint set in %storage?
::
++  our-bucket
  |=  url=@t
  ^-  ?
  =/  bas=path  /(scot %p our.bowl)/storage/(scot %da now.bowl)
  ?.  .^(? %gu (snoc bas %$))  |
  =/  r
    %-  mule  |.
    =/  j  .^(json %gx (weld bas /credentials/json))
    =/  end=@t
      %.  j
      =,  dejs:format
      (ot ['storage-update' (ot [%credentials (ou [%endpoint (un so)] ~)] ~)] ~)
    =?  end  !|(=('http://' (^end [3 7] end)) =('https://' (^end [3 8] end)))
      (cat 3 'https://' end)
    =(p:(need (de-purl:html url)) p:(need (de-purl:html end)))
  ?:(?=(%| -.r) | p.r)
::
::  json out
::
++  ui
  |=  [who=ship u=update]
  ^-  card
  =/  j  (pairs:enjs:format ~[ship+s+(scot %p who) up+(update-json u)])
  [%give %fact ~[/ui] %json !>(j)]
++  ui-sub
  |=  [who=ship =sub]
  ^-  card
  =/  j  (pairs:enjs:format ~[ship+s+(scot %p who) sub+(sub-json sub)])
  [%give %fact ~[/ui] %json !>(j)]
++  ui-off
  |=  who=ship
  ^-  card
  [%give %fact ~[/ui] %json !>((frond:enjs:format %off s+(scot %p who)))]
++  web-json
  ^-  json
  =,  enjs:format
  (pairs ~[front+b+front pals+b+pals-on])
++  ui-web
  ^-  card
  [%give %fact ~[/ui] %json !>((frond:enjs:format %web web-json))]
++  people-json
  ^-  json
  =,  enjs:format
  %-  pairs
  :~  pals+(ships-json pals)
      found+(pairs (turn ~(tap by found) |=([p=@p n=@ud] [(scot %p p) (numb n)])))
  ==
++  ui-people
  ^-  card
  [%give %fact ~[/ui] %json !>((frond:enjs:format %people people-json))]
++  ui-blocked
  ^-  card
  [%give %fact ~[/ui] %json !>((frond:enjs:format %blocked (ships-json blocked)))]
++  ships-json
  |=  s=(set ship)
  ^-  json
  a+(turn ~(tap in s) |=(p=ship s+(scot %p p)))
++  tracks-json
  |=  ts=tracks
  ^-  json
  a+(turn ~(val by ts) track-json)
++  sub-json
  |=  =sub
  ^-  json
  %-  pairs:enjs:format
  :~  follow+b+follow.sub
      status+s+status.sub
      tracks+(tracks-json tracks.sub)
      lists+(lists-json lists.sub)
  ==
++  lists-json
  |=  ps=playlists
  ^-  json
  a+(turn ~(val by ps) list-json)
++  list-json
  |=  p=playlist
  ^-  json
  =,  enjs:format
  %-  pairs
  :~  id+(numb id.p)
      title+s+title.p
      about+s+about.p
      art+s+art.p
      at+(time at.p)
      level+s+level.p
      slug+s+slug.p
      items+a+(turn items.p |=(i=item (pairs ~[who+s+(scot %p who.i) track+(track-json track.i)])))
  ==
++  update-json
  |=  u=update
  ^-  json
  =,  enjs:format
  %-  pairs
  :-  kind+s+-.u
  ?-  -.u
    %init       ~[tracks+(tracks-json tracks.station.u) lists+(lists-json lists.station.u)]
    %list       ~[list+(list-json playlist.u)]
    %unlist     ~[id+(numb id.u)]
    %track      ~[track+(track-json track.u)]
    %gone       ~[id+(numb id.u)]
    %comment    ~[id+(numb id.u) comment+(comment-json comment.u)]
    %uncomment  ~[id+(numb id.u) cid+(numb cid.u)]
    %like       ~[id+(numb id.u) who+s+(scot %p who.u) on+b+on.u]
    %plays      ~[id+(numb id.u) n+(numb n.u)]
  ==
++  comment-json
  |=  c=comment
  ^-  json
  =,  enjs:format
  %-  pairs
  :~  id+(numb id.c)
      who+s+(scot %p who.c)
      at+(time at.c)
      pos+(numb pos.c)
      text+s+text.c
      re+?~(re.c ~ (numb u.re.c))
  ==
++  track-json
  |=  t=track
  ^-  json
  =,  enjs:format
  %-  pairs
  :~  id+(numb id.t)
      title+s+title.t
      artist+s+artist.t
      about+s+about.t
      audio+s+audio.t
      art+s+art.t
      type+s+type.t
      size+(numb size.t)
      ms+(numb ms.t)
      peaks+s+peaks.t
      at+(time at.t)
      plays+(numb plays.t)
      likes+(ships-json likes.t)
      comments+a+(turn comments.t comment-json)
      level+s+level.t
      slug+s+slug.t
  ==
::  +pals: the ships we've added in %pals, as suggestions
::
++  pals
  ^-  (set ship)
  =/  bas=path  /(scot %p our.bowl)/pals/(scot %da now.bowl)
  ?.  .^(? %gu (snoc bas %$))  ~
  =/  r  (mule |.(.^((set ship) %gx (weld bas /targets/noun))))
  ?:(?=(%| -.r) ~ p.r)
++  state-json
  ^-  json
  =,  enjs:format
  %-  pairs
  :~  ship+s+(scot %p our.bowl)
      mine+(tracks-json mine)
      lists+(lists-json lists)
      blocked+(ships-json blocked)
      web+web-json
      people+people-json
      :-  %subs
      (pairs (turn ~(tap by subs) |=([s=@p =sub] [(scot %p s) (sub-json sub)])))
      :-  %files
      %-  pairs
      %+  turn  ~(tap by files)
      |=  [id=@ud fs=(list file)]
      :-  (crip (a-co:co id))
      a+(turn fs |=(f=file (pairs ~[bucket+s+bucket.f key+s+key.f])))
  ==
--
