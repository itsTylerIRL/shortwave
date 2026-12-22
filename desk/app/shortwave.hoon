::  shortwave: share audio from your ship
::
::    the files live in the s3 bucket %storage has the keys to; the ship
::    holds everything else: titles, waveforms, likes and comments.  each
::    ship hosts its own tracks and publishes them on /v1/tracks.  liking,
::    commenting and listening are pokes to the host, so ames vouches for
::    who did it, and the host passes the change on to everyone tuned in.
::
::    web ui at /apps/shortwave, owner only:
::
::      GET   /api/state
::      POST  /api/act       {do, ...}, see +act
::      POST  /api/delete    {url}: a presigned DELETE, sent from the ship
::                           because buckets seldom let web pages do it
::
::    public pages at /shortwave, for what the owner has made public:
::
::      GET   /shortwave             every track, if the whole page is public
::      GET   /shortwave/<id>        one track
::      GET   /shortwave/api/state   /shortwave/api/state/<id>
::      POST  /shortwave/api/act     like, comment; needs an urbit login
::
/-  *shortwave
/+  default-agent, dbug, server
|%
::  follow: kept in the feed; otherwise we're only having a look
::  status: %wait no answer yet, %live, %nope they refused us
+$  sub   [follow=? status=?(%wait %live %nope) =tracks]
+$  file  [bucket=@t key=@t]
+$  versioned-state  $%(state-0 state-1)
+$  state-0
  $:  %0
      next=@ud
      mine=tracks
      files=(map @ud (list file))
      heard=(jug @ud ship)
      blocked=(set ship)
      subs=(map ship sub)
  ==
::  open: tracks anyone with the link can see
::  front: everything is public, on one page
+$  state-1
  $:  %1
      next=@ud
      mine=tracks
      files=(map @ud (list file))
      heard=(jug @ud ship)
      blocked=(set ship)
      subs=(map ship sub)
      open=(set @ud)
      front=?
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
--
::
%-  agent:dbug
=|  state-1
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
  :_  this(next 1, front |)
  :~  [%pass /eyre/connect %arvo %e %connect [~ /apps/shortwave] dap.bowl]
      [%pass /eyre/connect %arvo %e %connect [~ /shortwave] dap.bowl]
  ==
::
++  on-save  !>(state)
++  on-load
  |=  =vase
  ^-  (quip card _this)
  =/  old  !<(versioned-state vase)
  ?-    -.old
      %1  `this(state old)
      %0
    :_  this(state [%1 next.old mine.old files.old heard.old blocked.old subs.old ~ |])
    [%pass /eyre/connect %arvo %e %connect [~ /shortwave] dap.bowl]~
  ==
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
      [%v1 %tracks ~]
    ?<  (~(has in blocked) src.bowl)
    :_  this
    [%give %fact ~ %shortwave-update !>(`update`[%init mine])]~
  ==
::
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?+    wire  (on-agent:def wire sign)
      [%hark ~]  `this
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
      =.  status.u.s  ?~(p.sign %live %nope)
      =?  tracks.u.s  ?=(^ p.sign)  ~
      :_  this(subs (~(put by subs) who u.s))
      [(ui-sub:hc who u.s)]~
    ::
        %fact
      ?.  ?=(%shortwave-update p.cage.sign)  `this
      =/  u  !<(update q.cage.sign)
      :_  this(subs (~(put by subs) who u.s(status %live, tracks (apply:hc tracks.u.s u))))
      [(ui:hc who u)]~
    ==
  ==
::
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?+    wire  (on-arvo:def wire sign-arvo)
      [%eyre %connect ~]  `this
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
::  +apply: what an update does to a ship's tracks.  hosts and listeners
::  both run this, so they can't drift apart
::
++  apply
  |=  [ts=tracks u=update]
  ^-  tracks
  =/  with
    |=  [id=@ud f=$-(track track)]
    =/  t  (~(get by ts) id)
    ?~(t ts (~(put by ts) id (f u.t)))
  ?-    -.u
      %init   tracks.u
      %track  (~(put by ts) id.track.u track.u)
      %gone   (~(del by ts) id.u)
      %plays  (with id.u |=(t=track t(plays n.u)))
      %comment
    (with id.u |=(t=track t(comments [comment.u comments.t])))
      %uncomment
    (with id.u |=(t=track t(comments (skip comments.t |=(c=comment =(id.c cid.u))))))
      %like
    %+  with  id.u
    |=(t=track t(likes ?:(on.u (~(put in likes.t) who.u) (~(del in likes.t) who.u))))
  ==
::  +spread: change one of our tracks and tell everyone
::
++  spread
  |=  u=update
  ^-  (quip card state-1)
  :_  state(mine (apply mine u))
  :~  [%give %fact ~[/v1/tracks] %shortwave-update !>(u)]
      (ui our.bowl u)
  ==
::  +take: someone (or us) did something to one of our tracks
::
++  take
  |=  [who=ship act=action]
  ^-  (quip card state-1)
  ?<  (~(has in blocked) who)
  =/  t  (~(got by mine) id.act)
  =*  d  deed.act
  ?-    -.d
      %like
    ?:  =(on.d (~(has in likes.t) who))  `state
    (spread %like id.t who on.d)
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
    =/  c=comment  [next who now.bowl (min pos.d ms.t) text.d]
    =.  next  +(next)
    =^  cards  state  (spread %comment id.t c)
    [(weld cards (tell who t text.d)) state]
  ==
::  +tell: a notification for a comment on our track
::
++  tell
  |=  [who=ship t=track text=@t]
  ^-  (list card)
  ?:  =(our.bowl who)  ~
  ?.  .^(? %gu /(scot %p our.bowl)/hark/(scot %da now.bowl)/$)  ~
  =/  act=hark-action-1
    :*  %new-yarn  &  &
        [~ ~ q.byk.bowl /track/(scot %ud id.t)]
        ~[[%ship who] ' commented on ' [%emph title.t] ': ' text]
        /apps/shortwave
        ~
    ==
  [%pass /hark %agent [our.bowl %hark] %poke %hark-action-1 !>(act)]~
::
++  watch
  |=  who=ship
  ^-  card
  [%pass /tune/(scot %p who) %agent [who dap.bowl] %watch /v1/tracks]
++  leave
  |=  who=ship
  ^-  card
  [%pass /tune/(scot %p who) %agent [who dap.bowl] %leave ~]
::  +tune: follow a ship, or have a look at one.  only the latest look
::  is kept
::
++  tune
  |=  [who=ship follow=?]
  ^-  (quip card state-1)
  =/  drop=(list ship)
    %+  murn  ~(tap by subs)
    |=([s=ship =sub] ?:(|(follow.sub =(s who)) ~ `s))
  =/  old  (~(get by subs) who)
  =/  new=sub  ?~(old [follow %wait ~] u.old(follow |(follow follow.u.old)))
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
  ^-  (quip card state-1)
  =/  give  (cury give-simple-payload:app:server eyre-id)
  =/  code  |=(n=@ud `(list card)`(give [[n ~] ~]))
  =/  full=(list @t)  site:(parse-request-line:server url.request.req)
  ?:  ?=([%shortwave *] full)  (public eyre-id req t.full)
  =/  site=(list @t)  ?.(?=([%apps %shortwave *] full) ~ t.t.full)
  ?.  authenticated.req
    ?:  ?=([%api *] site)  [(code 403) state]
    [(give (login-redirect:gen:server request.req)) state]
  =/  jon=json
    ?~  body.request.req  ~
    (fall (de:json:html q.u.body.request.req) ~)
  =/  post=?  ?=(%'POST' method.request.req)
  ?:  &(post (foreign header-list.request.req))  [(code 403) state]
  ?+    site  [(give not-found:gen:server) state]
      ~             [(give page) state]
      [%app ~]      [(give (ok 'text/javascript' /web/app/js)) state]
      [%s3 ~]       [(give (ok 'text/javascript' /web/s3/js)) state]
      [%audio ~]    [(give (ok 'text/javascript' /web/audio/js)) state]
      [%sigil ~]    [(give (ok 'text/javascript' /web/sigil/js)) state]
      [%style ~]    [(give (ok 'text/css' /web/style/css)) state]
      [%icon ~]     [(give (ok 'image/png' /web/icon/png)) state]
      [%api %state ~]  [(give (json-response:gen:server state-json)) state]
  ::
      [%api %act ~]
    ?.  post  [(code 405) state]
    =/  res  (act jon)
    ?~  res  [(code 400) state]
    [(weld -.u.res (code 204)) +.u.res]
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
  ^-  (quip card state-1)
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
  ?.  ?=(%'GET' method.request.req)  [(code 405) state]
  :_  state
  %-  give
  ?+    site  gone
      ~                ?.(front gone (public-page ~))
      [%app ~]         (ok 'text/javascript' /web/app/js)
      [%s3 ~]          (ok 'text/javascript' /web/s3/js)
      [%audio ~]       (ok 'text/javascript' /web/audio/js)
      [%sigil ~]       (ok 'text/javascript' /web/sigil/js)
      [%style ~]       (ok 'text/css' /web/style/css)
      [%icon ~]        (ok 'image/png' /web/icon/png)
      [%signed-in ~]   (ok 'text/html' /web/signed-in/html)
      [%signed ~]      (ok 'text/javascript' /web/signed/js)
      [%api %state ~]  ?.(front gone (public-state ~))
      [%api %state @ ~]
    =/  id  (rush i.t.t.site dem)
    ?.(&(?=(^ id) (shown u.id)) gone (public-state id))
  ::
      [@ ~]
    =/  id  (rush i.site dem)
    ?.(&(?=(^ id) (shown u.id)) gone (public-page id))
  ==
::  +shown: may anyone see this track?
::
++  shown
  |=  id=@ud
  ^-  ?
  &((~(has by mine) id) |(front (~(has in open) id)))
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
  |=  id=(unit @ud)
  ^-  simple-payload:http
  =/  ts=(list track)
    ?:  |(front ?=(~ id))  ~(val by mine)
    ~[(~(got by mine) u.id)]
  =/  me=(unit @p)  ?:((guest src.bowl) ~ `src.bowl)
  =,  enjs:format
  =/  j=json
    %-  pairs
    :~  host+s+(scot %p our.bowl)
        me+?~(me ~ s+(scot %p u.me))
        station+b+front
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
  |=  id=(unit @ud)
  ^-  simple-payload:http
  =/  t=(unit track)  ?~(id ~ (~(get by mine) u.id))
  =/  who=tape  (cite:title our.bowl)
  =/  name=tape
    ?~  t  "{who} on Shortwave"
    ?:  =('' artist.u.t)  (trip title.u.t)
    "{(trip title.u.t)} by {(trip artist.u.t)}"
  =/  about=tape
    ?~  t  "{(a-co:co ~(wyt by mine))} tracks"
    ?:  =('' about.u.t)  "{who} on Shortwave"
    (tufa (scag 200 (tuba (trip about.u.t))))
  =/  art=tape  ?~(t "" (trip art.u.t))
  =/  m=manx
    ;html(lang "en")
      ;head
        ;meta(charset "utf-8");
        ;meta(name "viewport", content "width=device-width, initial-scale=1, viewport-fit=cover");
        ;title:"{name}"
        ;meta(property "og:site_name", content "Shortwave");
        ;meta(property "og:type", content "{?~(t "website" "music.song")}");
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
  ^-  (unit (quip card state-1))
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
    =.  open  (~(del in open) u.id)
    `(spread %gone u.id)
  ::
  ::  who else may look: one track, or all of them
  ::
      %publish
    ?~  id  ~
    ?.  (~(has by mine) u.id)  ~
    =.  open  ?:((yes j) (~(put in open) u.id) (~(del in open) u.id))
    `[~[ui-web] state]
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
    ?.  (~(has by subs) u.who)  `[~ state]
    =.  subs  (~(del by subs) u.who)
    `[~[(leave u.who) (ui-off u.who)] state]
  ::
      %block
    ?~  who  ~
    ?:  =(our.bowl u.who)  ~
    =.  blocked  (~(put in blocked) u.who)
    `[~[[%give %kick ~[/v1/tracks] who] ui-blocked] state]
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
    `[%comment (fall (num j 'pos') 0) text]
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
    ==
  ?.(&((sane t) !=('' audio.t)) ~ `t)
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
  (pairs ~[front+b+front open+a+(turn ~(tap in open) numb)])
++  ui-web
  ^-  card
  [%give %fact ~[/ui] %json !>((frond:enjs:format %web web-json))]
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
  ~[follow+b+follow.sub status+s+status.sub tracks+(tracks-json tracks.sub)]
++  update-json
  |=  u=update
  ^-  json
  =,  enjs:format
  %-  pairs
  :-  kind+s+-.u
  ?-  -.u
    %init       ~[tracks+(tracks-json tracks.u)]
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
      blocked+(ships-json blocked)
      web+web-json
      pals+(ships-json pals)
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
