type asset = ComposerVideoTypes.asset
type action = ComposerVideoTypes.action
type state = ComposerVideoTypes.state
type idleState = ComposerVideoTypes.idleState

let \"NO_VIDEO": idleState
let createVideoState: (asset, Bindings.Abort.controller, VideoTelemetry.telemetry) => state
let videoReducer: (state, action) => state
@get external abortController: state => Bindings.Abort.controller = "abortController"
