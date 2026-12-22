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

type gifEncoding = {webm?: string, mp4?: string}

type gifResult = {
  success: bool,
  playerUri?: string,
  playerSources?: array<videoSource>,
  dimensions?: dimensions,
}

type aspectInput = {@as("type") type_: playerType, hasThumb: bool, width: float}
type aspect = {aspectRatio?: float, height?: float}
let embedPlayerSources: array<source>
let externalEmbedLabels: labels
let exemptExternalEmbedSources: Set.t<source>
let getEmbedPlayerMediaType: playerType => [#video | #audio | #gif | #other]
let parseEmbedPlayerFromUrl: string => option<params>
let getPlayerAspect: aspectInput => aspect
let getGifDims: (float, float, float) => dimensions
let getGiphyMetaUri: Bindings.Url.t => option<string>
let gifVideoSources: gifEncoding => array<videoSource>
let parseTenorGif: Bindings.Url.t => gifResult
let isTenorGifUri: Bindings.Url.input => bool
let parseKlipyGif: Bindings.Url.t => gifResult
let isKlipyGifUri: Bindings.Url.input => bool
let isGifEmbed: Bindings.Url.input => bool
