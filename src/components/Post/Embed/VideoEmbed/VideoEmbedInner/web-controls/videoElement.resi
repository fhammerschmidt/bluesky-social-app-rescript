type update = ReactState.BoolUpdate.update

type result = {
  play: unit => unit,
  pause: unit => unit,
  togglePlayPause: unit => unit,
  duration: float,
  currentTime: float,
  playing: bool,
  muted: bool,
  changeMuted: update => unit,
  buffering: bool,
  error: bool,
  canPlay: bool,
}

let useVideoElement: React.ref<Nullable.t<BrowserVideo.element>> => result
