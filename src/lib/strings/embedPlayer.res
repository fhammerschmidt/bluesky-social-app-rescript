module Url = Bindings.Url
module JsValue = Bindings.JsValue
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/env") external isWebSafari: bool = "IS_WEB_SAFARI"
@val external isDev: bool = "__DEV__"

let iframeHost = if isWeb {
  Bindings.BrowserLocation.host == "localhost:8100" ? "http://localhost:8100" : "https://bsky.app"
} else if isDev && !JsValue.isTruthy(Bindings.ProcessEnv.jestWorkerId) {
  "http://localhost:8100"
} else {
  "https://bsky.app"
}

type source = [
  | #youtube
  | #youtubeShorts
  | #twitch
  | #spotify
  | #soundcloud
  | #appleMusic
  | #vimeo
  | #giphy
  | #tenor
  | #klipy
  | #flickr
  | #bandcamp
  | #freemix
]

type playerType = [
  | #youtube_video
  | #youtube_short
  | #twitch_video
  | #spotify_album
  | #spotify_playlist
  | #spotify_song
  | #soundcloud_track
  | #soundcloud_set
  | #apple_music_playlist
  | #apple_music_album
  | #apple_music_song
  | #vimeo_video
  | #giphy_gif
  | #tenor_gif
  | #klipy_gif
  | #flickr_album
  | #bandcamp_album
  | #bandcamp_track
  | #freemix_track
]

let embedPlayerSources: array<source> = [
  #youtube,
  #youtubeShorts,
  #twitch,
  #spotify,
  #soundcloud,
  #appleMusic,
  #vimeo,
  #giphy,
  #tenor,
  #klipy,
  #flickr,
  #bandcamp,
  #freemix,
]

// All tags above have the JavaScript string representation.
external playerTypeString: playerType => string = "%identity"

let getEmbedPlayerMediaType = (type_: playerType) => {
  if (
    type_ == #youtube_video ||
    type_ == #youtube_short ||
    type_ == #twitch_video ||
    type_ == #vimeo_video
  ) {
    #video
  } else {
    let tag = playerTypeString(type_)
    if tag->String.endsWith("_gif") {
      #gif
    } else if (
      tag->String.startsWith("spotify_") ||
      tag->String.startsWith("soundcloud_") ||
      tag->String.startsWith("apple_music_") ||
      tag->String.startsWith("bandcamp_") ||
      tag->String.startsWith("freemix_")
    ) {
      #audio
    } else {
      #other
    }
  }
}

type labels = {
  youtube: string,
  youtubeShorts: string,
  vimeo: string,
  twitch: string,
  giphy: string,
  tenor: string,
  klipy: string,
  spotify: string,
  appleMusic: string,
  soundcloud: string,
  flickr: string,
  bandcamp: string,
  freemix: string,
}

let externalEmbedLabels: labels = {
  youtube: "YouTube",
  youtubeShorts: "YouTube Shorts",
  vimeo: "Vimeo",
  twitch: "Twitch",
  giphy: "GIPHY",
  tenor: "Tenor",
  klipy: "KLIPY",
  spotify: "Spotify",
  appleMusic: "Apple Music",
  soundcloud: "SoundCloud",
  flickr: "Flickr",
  bandcamp: "Bandcamp",
  freemix: "FreeMix",
}

// These sources are proxied through our CDN and do not require a warning.
let exemptExternalEmbedSources: Set.t<source> = Set.fromArray([#tenor, #klipy])

type dimensions = {height: float, width: float}
type videoSource = {src: string, @as("type") format: string}

type params = {
  @as("type") type_: playerType,
  playerUri: string,
  playerSources?: array<videoSource>,
  isGif?: bool,
  source: source,
  metaUri?: string,
  hideDetails?: bool,
  dimensions?: dimensions,
}

// These two optional properties are explicitly present (possibly undefined)
// on the original JavaScript result in specific provider branches.
@set external setHideDetails: (params, option<bool>) => unit = "hideDetails"
@set external setPlayerSources: (params, option<array<videoSource>>) => unit = "playerSources"

type gifEncoding = {webm?: string, mp4?: string}

type gifResult = {
  success: bool,
  playerUri?: string,
  playerSources?: array<videoSource>,
  dimensions?: dimensions,
}

type aspectInput = {@as("type") type_: playerType, hasThumb: bool, width: float}
type aspect = {aspectRatio?: float, height?: float}

let gifVideoSources = (encoding: gifEncoding) => {
  let sources = []
  switch encoding.webm {
  | Some(src) if JsValue.isTruthy(src) => sources->Array.push({src, format: "video/webm"})
  | _ => ()
  }
  switch encoding.mp4 {
  | Some(src) if JsValue.isTruthy(src) => sources->Array.push({src, format: "video/mp4"})
  | _ => ()
  }
  if isWebSafari {
    sources->Array.reverse
  }
  sources
}

let nonempty = value =>
  switch value {
  | Some(s) if JsValue.isTruthy(s) => Some(s)
  | _ => None
  }

let query = (url, name) => url->Url.searchParams->Url.get(name)->Null.toOption
let part = (parts, index) => parts[index]
let present = (parts, index) => part(parts, index)->nonempty
let partText = (parts, index) => part(parts, index)->Option.getOr("undefined")
let failure = (): gifResult => {success: false}

let validDimensions = url => {
  switch (query(url, "hh")->nonempty, query(url, "ww")->nonempty) {
  | (Some(h), Some(w)) =>
    let dimensions = {height: JsValue.toNumber(h), width: JsValue.toNumber(w)}
    if (
      Float.isNaN(dimensions.height) ||
      Float.isNaN(dimensions.width) ||
      dimensions.height <= 0.0 ||
      dimensions.width <= 0.0
    ) {
      None
    } else {
      Some(dimensions)
    }
  | _ => None
  }
}

let parseTenorGif = (url: Url.t) => {
  if url->Url.hostname != "media.tenor.com" {
    failure()
  } else {
    let parts = url->Url.pathname->String.split("/")
    switch (present(parts, 1), present(parts, 2)) {
    | (Some(id), Some(filename)) if id->String.includes("AAAAC") =>
      switch validDimensions(url) {
      | None => failure()
      | Some(dimensions) =>
        if isWeb {
          let webmUrl = `https://t.gifs.bsky.app/${id->String.replace(
              "AAAAC",
              "AAAP3",
            )}/${filename->String.replace(".gif", ".webm")}`
          let mp4Url = `https://t.gifs.bsky.app/${id->String.replace(
              "AAAAC",
              "AAAP1",
            )}/${filename->String.replace(".gif", ".mp4")}`
          {
            success: true,
            playerUri: mp4Url,
            playerSources: gifVideoSources({webm: webmUrl, mp4: mp4Url}),
            dimensions,
          }
        } else {
          {
            success: true,
            playerUri: `https://t.gifs.bsky.app/${id->String.replace(
                "AAAAC",
                "AAAAM",
              )}/${filename}`,
            dimensions,
          }
        }
      }
    | _ => failure()
    }
  }
}

let parseKlipyGif = (url: Url.t) => {
  if url->Url.hostname != "static.klipy.com" || !(url->Url.pathname->String.startsWith("/ii/")) {
    failure()
  } else {
    switch validDimensions(url) {
    | None => failure()
    | Some(dimensions) =>
      let webmSlug = query(url, "webm")->nonempty
      let mp4Slug = query(url, "mp4")->nonempty
      let playerUrl = Url.make(url->Url.href)
      playerUrl->Url.setHostname("k.gifs.bsky.app")
      let searchParams = playerUrl->Url.searchParams
      searchParams->Url.delete("hh")
      searchParams->Url.delete("ww")
      searchParams->Url.delete("mp4")
      searchParams->Url.delete("webm")
      if isWeb {
        let buildVideoUrl = (slug, ext) => {
          let u = Url.make(playerUrl->Url.href)
          let parts = u->Url.pathname->String.split("/")
          parts[parts->Array.length - 1] = `${slug}.${ext}`
          u->Url.setPathname(parts->Array.join("/"))
          u->Url.href
        }
        switch (webmSlug, mp4Slug) {
        | (None, None) => failure()
        | _ =>
          let webm = webmSlug->Option.map(slug => buildVideoUrl(slug, "webm"))
          let mp4 = mp4Slug->Option.map(slug => buildVideoUrl(slug, "mp4"))
          let sources = gifVideoSources({?webm, ?mp4})
          let fallback = switch mp4 {
          | Some(url) => url
          | None => webm->Option.getOrThrow
          }
          {success: true, playerUri: fallback, playerSources: sources, dimensions}
        }
      } else {
        {success: true, playerUri: playerUrl->Url.href, dimensions}
      }
    }
  }
}

let isTenorGifUri = input =>
  try {
    parseTenorGif(
      switch input {
      | Url.String(s) => Url.make(s)
      | Url.Url(u) => u
      },
    ).success
  } catch {
  | _ => false
  }

let isKlipyGifUri = input =>
  try {
    parseKlipyGif(
      switch input {
      | Url.String(s) => Url.make(s)
      | Url.Url(u) => u
      },
    ).success
  } catch {
  | _ => false
  }

let isGifEmbed = input => isTenorGifUri(input) || isKlipyGifUri(input)

let getPlayerAspect = ({type_, hasThumb, width}: aspectInput): aspect => {
  if type_ == #freemix_track {
    {height: 175.0}
  } else if !hasThumb {
    {aspectRatio: 16.0 /. 9.0}
  } else {
    switch type_ {
    | #youtube_short => {
        aspectRatio: 9.0 /.
        16.0 *. (Bindings.NativeDimensions.get("window").height < 600.0 ? 1.75 : 1.5),
      }
    | #spotify_album
    | #apple_music_album
    | #apple_music_playlist
    | #spotify_playlist
    | #soundcloud_set => {height: 380.0}
    | #spotify_song => {height: width <= 300.0 ? 155.0 : 232.0}
    | #soundcloud_track => {height: 165.0}
    | #apple_music_song => {height: 150.0}
    | #bandcamp_album | #bandcamp_track => {aspectRatio: 1.0}
    | _ => {aspectRatio: 16.0 /. 9.0}
    }
  }
}

let getGifDims = (originalHeight, originalWidth, viewWidth): dimensions => {
  let scaledHeight = originalHeight /. originalWidth *. viewWidth
  {height: scaledHeight > 250.0 ? 250.0 : scaledHeight, width: 250.0 /. scaledHeight *. viewWidth}
}

let simple = (type_, source, playerUri): option<params> => Some({type_, source, playerUri})
let giphyRegex = /media(?:[0-4]\.giphy\.com|\.giphy\.com)/i
let gifFilenameRegex = /^(\S+)\.(webp|gif|mp4)$/i
let freemixRkeyRegex = /^[2-7a-z]{13}$/
let freemixHosts = ["app.freemix.fm", "staging.freemix.fm"]

let parseYouTubeStart = timestamp =>
  switch timestamp {
  | None => 0.0
  | Some(t) =>
    switch /^(?:(\d+)h)?(?:(\d+)m)?(?:(\d+)s?)?$/->RegExp.exec(t) {
    | None => 0.0
    | Some(result) =>
      switch result->RegExp.Result.matches {
      | [h, m, s] =>
        JsValue.toNumber(h->Option.getOr("0")) *. 3600.0 +.
        JsValue.toNumber(m->Option.getOr("0")) *. 60.0 +.
        JsValue.toNumber(s->Option.getOr("0"))
      | _ => 0.0
      }
    }
  }

let youtubeUri = (videoId, seek) =>
  `${iframeHost}/iframe/youtube.html?videoId=${videoId}&start=${seek->Float.toString}`

let parseYoutube = (url, parts, shortHost) => {
  if shortHost {
    let seek = parseYouTubeStart(query(url, "t"))
    present(parts, 1)->Option.flatMap(videoId =>
      simple(#youtube_video, #youtube, youtubeUri(videoId, seek))
    )
  } else {
    let page = part(parts, 1)
    let isShorts = page == Some("shorts")
    let isLive = page == Some("live")
    let videoId = if isShorts || isLive {
      present(parts, 2)
    } else {
      query(url, "v")->nonempty
    }
    let seek = parseYouTubeStart(query(url, "t"))
    switch videoId {
    | None => None
    | Some(id) =>
      let params: params = {
        type_: isShorts ? #youtube_short : #youtube_video,
        source: isShorts ? #youtubeShorts : #youtube,
        playerUri: youtubeUri(id, seek),
      }
      params->setHideDetails(isShorts ? Some(true) : None)
      Some(params)
    }
  }
}

let parseTwitch = parts => {
  let parent = isWeb ? Bindings.BrowserLocation.hostname : "localhost"
  let channelOrVideo = part(parts, 1)
  let clipOrId = part(parts, 2)
  if channelOrVideo == Some("videos") {
    simple(
      #twitch_video,
      #twitch,
      `https://player.twitch.tv/?volume=0.5&!muted&autoplay&video=${partText(
          parts,
          2,
        )}&parent=${parent}`,
    )
  } else if clipOrId == Some("clip") {
    simple(
      #twitch_video,
      #twitch,
      `https://clips.twitch.tv/embed?volume=0.5&autoplay=true&clip=${partText(
          parts,
          3,
        )}&parent=${parent}`,
    )
  } else {
    channelOrVideo
    ->nonempty
    ->Option.flatMap(channel =>
      simple(
        #twitch_video,
        #twitch,
        `https://player.twitch.tv/?volume=0.5&!muted&autoplay&channel=${channel}&parent=${parent}`,
      )
    )
  }
}

let parseSpotify = parts =>
  switch present(parts, 2) {
  | None => None
  | Some(idOrType) =>
    let typeOrLocale = part(parts, 1)
    let id = part(parts, 3)->Option.getOr(idOrType)
    let make = (kind, type_) =>
      simple(type_, #spotify, `https://open.spotify.com/embed/${kind}/${id}`)
    if typeOrLocale == Some("playlist") || idOrType == "playlist" {
      make("playlist", #spotify_playlist)
    } else if typeOrLocale == Some("album") || idOrType == "album" {
      make("album", #spotify_album)
    } else if typeOrLocale == Some("track") || idOrType == "track" {
      make("track", #spotify_song)
    } else if typeOrLocale == Some("episode") || idOrType == "episode" {
      make("episode", #spotify_song)
    } else if typeOrLocale == Some("show") || idOrType == "show" {
      make("show", #spotify_song)
    } else {
      None
    }
  }

let parseSoundcloud = (url, parts) =>
  switch (present(parts, 1), present(parts, 2)) {
  | (Some(_), Some(trackOrSets)) =>
    let type_ =
      trackOrSets == "sets" && present(parts, 3)->Option.isSome
        ? #soundcloud_set
        : #soundcloud_track
    simple(
      type_,
      #soundcloud,
      `https://w.soundcloud.com/player/?url=${url}&auto_play=true&visual=false&hide_related=true`,
    )
  | _ => None
  }

let parseAppleMusic = (url, parts) => {
  let songId = query(url, "i")->nonempty
  if parts->Array.length == 5 {
    let embedUri = `https://embed.music.apple.com${url->Url.pathname}${switch songId {
      | Some(id) => `?i=${id}`
      | None => ""
      }}`
    switch part(parts, 2) {
    | Some("playlist") => simple(#apple_music_playlist, #appleMusic, embedUri)
    | Some("album") =>
      simple(songId->Option.isSome ? #apple_music_song : #apple_music_album, #appleMusic, embedUri)
    | Some("song") => simple(#apple_music_song, #appleMusic, embedUri)
    | _ => None
    }
  } else {
    None
  }
}

let parseVimeo = (url, parts) =>
  switch present(parts, 1) {
  | None => None
  | Some(videoId) =>
    let hash = switch present(parts, 2) {
    | Some(hash) => Some(hash)
    | None => query(url, "h")->nonempty
    }
    let playerUrl = Url.make(`https://player.vimeo.com/video/${videoId}`)
    let searchParams = playerUrl->Url.searchParams
    switch hash {
    | Some(hash) if /^[a-f0-9]+$/i->RegExp.test(hash) => searchParams->Url.set("h", hash)
    | _ => ()
    }
    searchParams->Url.set("autoplay", "1")
    simple(#vimeo_video, #vimeo, playerUrl->Url.toString)
  }

let giphy = (id): option<params> => Some({
  type_: #giphy_gif,
  source: #giphy,
  isGif: true,
  hideDetails: true,
  metaUri: `https://giphy.com/gifs/${id}`,
  playerUri: `https://i.giphy.com/media/${id}/200.webp`,
})

let parseGiphyHomepage = parts =>
  switch (part(parts, 1), present(parts, 2)) {
  | (Some("gifs"), Some(nameAndId)) =>
    nameAndId->String.split("-")->Array.pop->nonempty->Option.flatMap(giphy)
  | _ => None
  }

let parseGiphyMedia = parts => {
  if part(parts, 1) == Some("media") {
    switch present(parts, 3) {
    | Some(idOrFilename) if gifFilenameRegex->RegExp.test(idOrFilename) => giphy(partText(parts, 2))
    | _ =>
      switch present(parts, 4) {
      | Some(filename) if gifFilenameRegex->RegExp.test(filename) => giphy(partText(parts, 3))
      | _ => None
      }
    }
  } else {
    None
  }
}

let parseGiphyImage = parts =>
  switch (present(parts, 1), present(parts, 2)) {
  | (Some("media"), Some(filename)) => giphy(partText(filename->String.split("."), 0))
  | (Some(mediaOrFilename), _) => giphy(partText(mediaOrFilename->String.split("."), 0))
  | _ => None
  }

let parseFlickr = url => {
  let pathname = url->Url.pathname
  let i = ref(pathname->String.length - 1)
  while i.contents > 0 && pathname->String.charAt(i.contents) == "/" {
    i := i.contents - 1
  }
  let parts = pathname->String.slice(~start=1, ~end=i.contents + 1)->String.split("/")
  switch parts {
  | ["photos", _, "albums", id] =>
    simple(#flickr_album, #flickr, `https://embedr.flickr.com/photosets/${id}`)
  | ["groups", id, "pool"] =>
    simple(#flickr_album, #flickr, `https://embedr.flickr.com/groups/${id}`)
  | _ => None
  }
}

let parseFlickrShort = parts => {
  let b58alph = "123456789abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ"
  // Match the original unchecked destructuring: if the segment is missing,
  // the native for-of throws rather than accepting a different URL.
  let idBase58Enc = parts->Array.getUnsafe(2)
  let id = ref(0n)
  let valid = ref(true)
  // Only ASCII characters from the Base58 alphabet are accepted.
  for char of idBase58Enc->String.asIterable {
    let nextIdx = b58alph->String.indexOf(char)
    if nextIdx >= 0 {
      id := id.contents->BigInt.mul(58n)->BigInt.add(BigInt.fromInt(nextIdx))
    } else {
      valid := false
      break
    }
  }
  if !valid.contents {
    None
  } else {
    let formattedId = id.contents->BigInt.toString
    switch part(parts, 1) {
    | Some("go") =>
      simple(
        #flickr_album,
        #flickr,
        `https://embedr.flickr.com/groups/${formattedId->String.slice(
            ~start=0,
            ~end=-2,
          )}@N${formattedId->String.slice(~start=-2)}`,
      )
    | Some("s") =>
      simple(#flickr_album, #flickr, `https://embedr.flickr.com/photosets/${formattedId}`)
    | _ => None
    }
  }
}

let parseBandcamp = (url, parts) => {
  let playerUri = () =>
    `https://bandcamp.com/EmbeddedPlayer/url=${encodeURIComponent(
        url->Url.href,
      )}/size=large/bgcol=ffffff/linkcol=0687f5/minimal=true/transparent=true/`
  switch part(parts, 1) {
  | Some("album") => simple(#bandcamp_album, #bandcamp, playerUri())
  | Some("track") => simple(#bandcamp_track, #bandcamp, playerUri())
  | _ => None
  }
}

let parseFreemix = (hostname, parts) => {
  let segments = parts->Array.filter(JsValue.isTruthy)
  switch segments {
  | ["track", actor, rkey] if freemixRkeyRegex->RegExp.test(rkey) =>
    simple(#freemix_track, #freemix, `https://${hostname}/embed/${actor}/${rkey}`)
  | _ => None
  }
}

let gifParams = (gifResult: gifResult, type_, source) => {
  switch (gifResult.success, gifResult.playerUri, gifResult.dimensions) {
  | (true, Some(playerUri), Some(dimensions)) =>
    let params: params = {type_, source, isGif: true, hideDetails: true, playerUri, dimensions}
    params->setPlayerSources(gifResult.playerSources)
    Some(params)
  | _ => None
  }
}

let parseEmbedPlayerFromUrl = url => {
  let parsed = try Some(Url.make(url)) catch {
  | _ => None
  }
  switch parsed {
  | None => None
  | Some(urlp) =>
    let hostname = urlp->Url.hostname
    let parts = urlp->Url.pathname->String.split("/")
    switch hostname {
    | "youtu.be" => parseYoutube(urlp, parts, true)
    | "www.youtube.com" | "youtube.com" | "m.youtube.com" | "music.youtube.com" =>
      parseYoutube(urlp, parts, false)
    | "twitch.tv" | "www.twitch.tv" | "m.twitch.tv" => parseTwitch(parts)
    | "open.spotify.com" => parseSpotify(parts)
    | "soundcloud.com" | "www.soundcloud.com" => parseSoundcloud(url, parts)
    | "music.apple.com" => parseAppleMusic(urlp, parts)
    | "vimeo.com" | "www.vimeo.com" => parseVimeo(urlp, parts)
    | "giphy.com" | "www.giphy.com" => parseGiphyHomepage(parts)
    | "i.giphy.com" | "www.i.giphy.com" => parseGiphyImage(parts)
    | "media.tenor.com" => gifParams(parseTenorGif(urlp), #tenor_gif, #tenor)
    | "static.klipy.com" => gifParams(parseKlipyGif(urlp), #klipy_gif, #klipy)
    | "www.flickr.com" | "flickr.com" => parseFlickr(urlp)
    | "flic.kr" => parseFlickrShort(parts)
    | _ =>
      let gif = if giphyRegex->RegExp.test(hostname) {
        parseGiphyMedia(parts)
      } else {
        None
      }
      switch gif {
      | Some(_) as result => result
      | None =>
        if /^[a-z\d][a-z\d-]{2,}[a-z\d]\.bandcamp\.com$/i->RegExp.test(hostname) {
          parseBandcamp(urlp, parts)
        } else if freemixHosts->Array.includes(hostname) {
          parseFreemix(hostname, parts)
        } else {
          None
        }
      }
    }
  }
}

let getGiphyMetaUri = url => {
  let hostname = url->Url.hostname
  if giphyRegex->RegExp.test(hostname) || hostname == "i.giphy.com" {
    switch parseEmbedPlayerFromUrl(url->Url.toString) {
    | Some({type_: #giphy_gif, metaUri}) => Some(metaUri)
    | _ => None
    }
  } else {
    None
  }
}
