type props = {children: React.element}
let \"Provider": React.component<props>
let useVideoVolumeState: unit => (float, ReactState.FloatUpdate.update => unit)
let useVideoMuteState: unit => (bool, ReactState.BoolUpdate.update => unit)

let make: React.component<props>
