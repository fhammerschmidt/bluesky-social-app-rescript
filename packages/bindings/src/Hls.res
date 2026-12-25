// hls.js's minified entry exposes the same constructor as the typed package.
type constructor
type imported = {default: constructor}
@val external load: @as("hls.js/dist/hls.min") _ => promise<imported> = "import"

type instance
type config
@get external config: instance => config = "config"
@set external setMaxMaxBufferLength: (config, float) => unit = "maxMaxBufferLength"
@set external setSubtitleTrack: (instance, int) => unit = "subtitleTrack"

// The constructor is loaded lazily; retain its actual static fields and class.
type initConfig = {maxMaxBufferLength: float, startLevel: int}

@val @scope("Reflect")
external construct: (constructor, array<initConfig>) => instance = "construct"

@send external isSupported: constructor => bool = "isSupported"
type defaultConfig = {startLevel: int}
@get external defaultConfig: constructor => defaultConfig = "DefaultConfig"
@send external attachMedia: (instance, BrowserVideo.element) => unit = "attachMedia"
@send external loadSource: (instance, string) => unit = "loadSource"
@send external detachMedia: instance => unit = "detachMedia"
@send external destroy: instance => unit = "destroy"
@get external bandwidthEstimate: instance => float = "bandwidthEstimate"
@set external setBandwidthEstimate: (instance, float) => unit = "bandwidthEstimate"
@get external nextAutoLevel: instance => float = "nextAutoLevel"

type fragment
@unboxed type fragmentNumber = Number(float) | @as("initSegment") InitSegment
@get external fragmentNumber: fragment => fragmentNumber = "sn"
@get external fragmentStart: fragment => float = "start"
@get external fragmentEnd: fragment => float = "end"
@get external fragmentLevel: fragment => int = "level"
@get external fragmentKind: fragment => string = "type"
@get external fragmentDuration: fragment => float = "duration"
@get external fragmentCc: fragment => float = "cc"

type fragmentData = {frag: fragment}
type subtitleTrack
type subtitleData = {subtitleTracks: array<subtitleTrack>}
type errorData
type response
@get external response: errorData => Nullable.t<response> = "response"
@get external responseCode: response => int = "code"
@get external fatal: errorData => bool = "fatal"
@get external details: errorData => string = "details"
@get external errorKind: errorData => string = "type"
@get external error: errorData => JsError.t = "error"
@get external sourceBufferName: errorData => option<string> = "sourceBufferName"
@get external parent: errorData => option<string> = "parent"
@get external reason: errorData => option<string> = "reason"
@get external errorFragment: errorData => option<fragment> = "frag"
@get external errorCode: JsError.t => option<int> = "code"
@get external errorName: JsError.t => string = "name"
@val @scope("console") external logError: JsError.t => unit = "error"

type event<'a>
type flushData = {startOffset: float, endOffset: float, @as("type") kind: [#video | #audio]}

type eventSet = {
  @as("FRAG_LOADED") fragLoaded: event<unknown>,
  @as("SUBTITLE_TRACKS_UPDATED") subtitleTracksUpdated: event<subtitleData>,
  @as("SUBTITLE_FRAG_PROCESSED") subtitleFragProcessed: event<unknown>,
  @as("FRAG_BUFFERED") fragBuffered: event<fragmentData>,
  @as("FRAG_CHANGED") fragChanged: event<fragmentData>,
  @as("ERROR") error: event<errorData>,
  @as("BUFFER_FLUSHING") bufferFlushing: event<flushData>,
}

@get external events: constructor => eventSet = "Events"
@send external on: (instance, event<'a>, (event<'a>, 'a) => unit) => unit = "on"
@send external onSimple: (instance, event<'a>, unit => unit) => unit = "on"
@send external trigger: (instance, event<flushData>, flushData) => unit = "trigger"
