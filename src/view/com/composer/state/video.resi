let \"NO_VIDEO": ComposerVideoTypes.idleState

let createVideoState: (
  ComposerVideoTypes.asset,
  Abort.controller,
  VideoTelemetry.telemetry,
) => ComposerVideoTypes.state

let videoReducer: (ComposerVideoTypes.state, ComposerVideoTypes.action) => ComposerVideoTypes.state
let processVideo: VideoProcessTypes.processor<promise<unit>>
