// The native player is owned by Expo; no JS wrapper or reconstructed instance.
type player
type timeUpdate = {currentTime: float}
@get external duration: player => float = "duration"
@send external seekBy: (player, float) => unit = "seekBy"

@module("expo")
external useEventListener: (player, [#timeUpdate], timeUpdate => unit) => unit = "useEventListener"

let useTimeUpdate = (player, listener) => useEventListener(player, #timeUpdate, listener)
