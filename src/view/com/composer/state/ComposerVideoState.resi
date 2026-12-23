type asset = ComposerVideoTypes.asset
type action = ComposerVideoTypes.action
type state = ComposerVideoTypes.state
type idleState = ComposerVideoTypes.idleState

let \"NO_VIDEO": idleState
let createVideoState: (asset, Bindings.Abort.controller, VideoTelemetry.telemetry) => state
let videoReducer: (state, action) => state
@get external abortController: state => Bindings.Abort.controller = "abortController"

@get external status: state => string = "status"
@get external progress: state => float = "progress"
@get external asset: state => Nullable.t<asset> = "asset"
@get external video: state => Nullable.t<ComposerVideoTypes.compressedVideo> = "video"
@get external altText: state => string = "altText"
@get external captions: state => array<ComposerVideoTypes.captionsTrack> = "captions"
