// HTMLMediaElement operations used by the browser player. Keep native method
// receivers and listener identities, including AbortSignal-based cleanup.
type element
@get external currentTime: element => float = "currentTime"
@set external setCurrentTime: (element, float) => unit = "currentTime"
@get external duration: element => float = "duration"
@get external muted: element => bool = "muted"
@set external setMuted: (element, bool) => unit = "muted"
@get external paused: element => bool = "paused"
@get external ended: element => bool = "ended"
@get external volume: element => float = "volume"
@set external setVolume: (element, float) => unit = "volume"
@get external readyState: element => int = "readyState"
@val @scope("HTMLMediaElement") external haveFutureData: int = "HAVE_FUTURE_DATA"

// Older browsers may return undefined rather than a Promise.
@send external play: element => option<promise<unit>> = "play"
@send external pause: element => unit = "pause"

type event = [
  | #timeupdate
  | #durationchange
  | #play
  | #pause
  | #volumechange
  | #error
  | #canplaythrough
  | #waiting
  | #playing
  | #stalled
  | #ended
]

type eventOptions = {signal: Abort.signal}

@send
external addListener: (element, event, unit => unit, eventOptions) => unit = "addEventListener"

@send
external addCanPlayListener: (
  element,
  @as("canplay") _,
  unit => promise<unit>,
  eventOptions,
) => unit = "addEventListener"

@get @return(nullable) external fastSeekValue: element => option<float => unit> = "fastSeek"
@send external fastSeek: (element, float) => unit = "fastSeek"

// Browser DOM refs have the same object identity as React's raw DOM ref.
external domRef: React.ref<Nullable.t<element>> => JsxDOM.domRef = "%identity"
@get external mediaTarget: ReactEvent.Media.t => element = "currentTarget"
@get external networkState: element => int = "networkState"
@get external seeking: element => bool = "seeking"
type mediaError
@get external error: element => Nullable.t<mediaError> = "error"
@get external errorCode: mediaError => int = "code"
@get external errorMessage: mediaError => string = "message"

// TextTrackList and TextTrackCueList are live browser collections, not arrays.
type textTracks
type textTrack
type cues
type cue
@get external textTracks: element => textTracks = "textTracks"
@get external trackCount: textTracks => int = "length"
@get_index external trackAt: (textTracks, int) => textTrack = ""
@get external cues: textTrack => Nullable.t<cues> = "cues"
@get external cueCount: cues => int = "length"
@get_index external cueAt: (cues, int) => cue = ""
@set external setSnapToLines: (cue, bool) => unit = "snapToLines"
@set external setLine: (cue, float) => unit = "line"
@get external mode: textTrack => [#showing | #hidden | #disabled] = "mode"
@set external setMode: (textTrack, [#showing | #hidden | #disabled]) => unit = "mode"

// Mirror hls.js's constructor lookup without assuming a browser global exists.
type globalScope
type mediaSource
@val external globalSelf: globalScope = "self"
@get external managedMediaSource: globalScope => option<mediaSource> = "ManagedMediaSource"
@get external mediaSource: globalScope => option<mediaSource> = "MediaSource"
@get external webKitMediaSource: globalScope => option<mediaSource> = "WebKitMediaSource"
@get external isTypeSupportedValue: mediaSource => unknown = "isTypeSupported"
@send external isTypeSupported: (mediaSource, string) => bool = "isTypeSupported"
@val @scope("document") external visibilityState: string = "visibilityState"

// A zero-argument application handler may be passed directly to React DOM;
// preserve the original function reference and its native event argument.
external mediaHandler: (unit => unit) => ReactEvent.Media.t => unit = "%identity"

@val external videoEncoder: unknown = "VideoEncoder"
@val external videoDecoder: unknown = "VideoDecoder"
let hasWebCodecs = () => typeof(videoEncoder) != #undefined && typeof(videoDecoder) != #undefined

@val @scope("document") external createElement: [#video] => element = "createElement"
@set external setPreload: (element, [#metadata]) => unit = "preload"
@set external setSrc: (element, string) => unit = "src"
@get external videoWidth: element => float = "videoWidth"
@get external videoHeight: element => float = "videoHeight"
@set external setOnLoadedMetadata: (element, unit => unit) => unit = "onloadedmetadata"
@set external setOnError: (element, unit => unit) => unit = "onerror"

@val @scope("document")
external addVisibilityListener: (@as("visibilitychange") _, unit => unit) => unit =
  "addEventListener"

@val @scope("document")
external removeVisibilityListener: (@as("visibilitychange") _, unit => unit) => unit =
  "removeEventListener"
