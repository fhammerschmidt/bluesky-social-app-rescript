type props = {
  duration: float,
  currentTime: float,
  onSeek: float => unit,
  onSeekEnd: unit => unit,
  onSeekStart: unit => unit,
  seekLeft: unit => unit,
  seekRight: unit => unit,
  togglePlayPause: unit => unit,
  drawFocus: unit => unit,
}

let \"Scrubber": React.component<props>
let make: React.component<props>
