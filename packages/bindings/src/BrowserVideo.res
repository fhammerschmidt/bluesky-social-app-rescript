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
