let playbackStartThresholdSeconds: float
let minPlaybackDurationSegmentMs: float
let maxPlaybackProgressGapMs: float
let playbackDurationCheckpointMs: float
let loopRestartWindowSeconds: float
let loopSeamWindowMs: float
let hasPlaybackStarted: float => bool

type heldReason = [#paused | #buffering]

type endReason = [
  | heldReason
  | #deactivated
  | #backgrounded
  | #checkpoint
  | #ended
  | #error
  | #unmounted
  | #looped
  | #muteChanged
  | #fullscreenChanged
]

type segment = {
  playbackSessionId: string,
  segmentIndex: float,
  durationMs: float,
  endReason: endReason,
  loop: float,
}

type tracker = {
  observeProgress: float => unit,
  setActive: bool => unit,
  setPlaying: bool => unit,
  setForeground: bool => unit,
  setBuffering: bool => unit,
  flush: endReason => unit,
  split: endReason => unit,
  isHolding: unit => bool,
}

type options = {
  onSegment: segment => unit,
  onHoldResolved?: bool => unit,
  now?: unit => float,
  playbackSessionId?: string,
  enabled?: bool,
}

let createPlaybackDurationTracker: options => tracker
