// The native player is owned by Expo; no JS wrapper or reconstructed instance.
type player
type timeUpdate = {currentTime: float}
@get external duration: player => float = "duration"
@send external seekBy: (player, float) => unit = "seekBy"

@module("expo")
external useEventListener: (player, [#timeUpdate], timeUpdate => unit) => unit = "useEventListener"

let useTimeUpdate = (player, listener) => useEventListener(player, #timeUpdate, listener)

type status = [#idle | #loading | #readyToPlay | #error]
type statusError = {message: Nullable.t<string>}
type statusChange = {status: status, error: Nullable.t<statusError>}
type playingChange = {isPlaying: bool}
type mutedChange = {muted: bool}
type sourceLoad = {videoSource: unknown, duration: float}

@get external status: player => status = "status"
@get external playing: player => bool = "playing"
@get external muted: player => bool = "muted"
@send external play: player => unit = "play"
@send external pause: player => unit = "pause"

@module("expo")
external useStatusChange: (player, @as("statusChange") _, statusChange => unit) => unit =
  "useEventListener"

@module("expo")
external usePlayingChange: (player, @as("playingChange") _, playingChange => unit) => unit =
  "useEventListener"

@module("expo")
external useMutedChange: (player, @as("mutedChange") _, mutedChange => unit) => unit =
  "useEventListener"

@module("expo")
external useSourceLoad: (player, @as("sourceLoad") _, sourceLoad => unit) => unit =
  "useEventListener"

@module("expo")
external usePlayingEvent: (player, @as("playingChange") _, playingChange) => playingChange =
  "useEvent"

module View = {
  type props = {
    accessible: bool,
    style: NativeStyle.t,
    player: player,
    nativeControls: bool,
    contentFit: [#cover | #contain],
    accessibilityIgnoresInvertColors: bool,
  }

  @module("expo-video") external make: React.component<props> = "VideoView"
}

@module("expo-video") external createPlayer: string => player = "createVideoPlayer"
@set external setLoop: (player, bool) => unit = "loop"
@set external setTimeUpdateInterval: (player, float) => unit = "timeUpdateEventInterval"
@send external replace: (player, string) => unit = "replace"
@send external release: player => unit = "release"
