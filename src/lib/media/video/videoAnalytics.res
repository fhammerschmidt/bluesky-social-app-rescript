let playbackStartThresholdSeconds = 0.05
let minPlaybackDurationSegmentMs = 250.0
let maxPlaybackProgressGapMs = 2500.0
let playbackDurationCheckpointMs = 30000.0
// Native embed progress is whole seconds; a jump near the start counts as a loop.
let loopRestartWindowSeconds = 1.5
// Hold pauses/stalls briefly so a loop seam can end the segment as #looped.
let loopSeamWindowMs = 2000.0

let hasPlaybackStarted = progressSeconds =>
  Bindings.JsValue.isFiniteNumber(progressSeconds) &&
  progressSeconds >= playbackStartThresholdSeconds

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

type held = {endReason: heldReason, timer: Bindings.Timer.timeoutId}
@val @scope("performance") external performanceNow: unit => float = "now"
@get external holdCallback: options => Nullable.t<bool => unit> = "onHoldResolved"

// Wall-clock time between advancing callbacks counts; seeks and stalls do not inflate it.
let createPlaybackDurationTracker = (options: options): tracker => {
  let onSegment = options.onSegment
  let now = switch options.now {
  | Some(now) => now
  | None => () => performanceNow()
  }
  let playbackSessionId = switch options.playbackSessionId {
  | Some(id) => id
  | None => Bindings.Nanoid.nonSecure()
  }
  let enabled = options.enabled->Option.getOr(true)
  let onHoldResolved = holdCallback(options)
  let notifyHold = looped =>
    switch onHoldResolved {
    | Nullable.Value(f) => f(looped)
    | _ => ()
    }
  let active = ref(false)
  let playing = ref(false)
  let foreground = ref(true)
  let buffering = ref(false)
  let lastPosition = ref(None)
  let lastObservedAt = ref(None)
  let accumulatedMs = ref(0.0)
  let segmentIndex = ref(0.0)
  let loop = ref(0.0)
  // Survives pauses, so replay after ending still counts as a new loop.
  let lastSessionPosition = ref(None)
  let held: ref<option<held>> = ref(None)
  let eligible = () =>
    enabled && active.contents && playing.contents && foreground.contents && !buffering.contents
  let resetObservation = () => {
    lastPosition := None
    lastObservedAt := None
  }
  let emit = (endReason: endReason) => {
    let durationMs = Math.round(accumulatedMs.contents)
    accumulatedMs := 0.0
    if !(durationMs < minPlaybackDurationSegmentMs) {
      let index = segmentIndex.contents
      segmentIndex := index +. 1.0
      onSegment({
        playbackSessionId,
        segmentIndex: index,
        durationMs,
        endReason,
        loop: loop.contents,
      })
    }
  }
  // Held reason wins unless the new reason is final; flush then send immediately.
  let release = endReason =>
    switch held.contents {
    | None => ()
    | Some(current) =>
      Bindings.Timer.clearTimeout(current.timer)
      held := None
      emit(
        switch endReason {
        | Some(#backgrounded) => #backgrounded
        | Some(#unmounted) => #unmounted
        | _ => (current.endReason :> endReason)
        },
      )
      notifyHold(false)
    }
  let end = endReason => {
    release(Some(endReason))
    emit(endReason)
  }
  let hold = (endReason: heldReason) => {
    if held.contents->Option.isNone {
      held := Some({
        endReason,
        timer: Bindings.Timer.setTimeout(() => release(None), loopSeamWindowMs),
      })
    }
  }
  let flush = endReason => {
    resetObservation()
    end(endReason)
  }
  let transition = (update, endReason: endReason) => {
    let wasEligible = eligible()
    update()
    if wasEligible && !eligible() {
      resetObservation()
      switch endReason {
      | #paused => hold(#paused)
      | #buffering => hold(#buffering)
      | _ => end(endReason)
      }
    }
    if !wasEligible && eligible() {
      resetObservation()
    }
  }
  let observeProgress = positionSeconds => {
    if !eligible() || !Bindings.JsValue.isFiniteNumber(positionSeconds) {
      resetObservation()
    } else {
      let observedAt = now()
      switch (lastObservedAt.contents, lastPosition.contents) {
      | (Some(lastAt), Some(lastPos)) if positionSeconds !== lastPos =>
        let elapsed = observedAt -. lastAt
        if elapsed > 0.0 && elapsed <= maxPlaybackProgressGapMs {
          accumulatedMs := accumulatedMs.contents +. elapsed
        }
      | _ => ()
      }
      let looped = switch lastSessionPosition.contents {
      | Some(last) => positionSeconds < last && positionSeconds <= loopRestartWindowSeconds
      | None => false
      }
      if looped {
        let wasHeld = held.contents->Option.isSome
        switch held.contents {
        | Some(current) =>
          Bindings.Timer.clearTimeout(current.timer)
          held := None
        | None => ()
        }
        emit(#looped)
        loop := loop.contents +. 1.0
        if wasHeld {
          notifyHold(true)
        }
      } else if held.contents->Option.isSome {
        release(None)
      } else if accumulatedMs.contents >= playbackDurationCheckpointMs {
        emit(#checkpoint)
      }
      lastPosition := Some(positionSeconds)
      lastObservedAt := Some(observedAt)
      lastSessionPosition := Some(positionSeconds)
    }
  }
  {
    observeProgress,
    setActive: value => transition(() => active := value, #deactivated),
    setPlaying: value => transition(() => playing := value, #paused),
    setForeground: value => transition(() => foreground := value, #backgrounded),
    setBuffering: value => transition(() => buffering := value, #buffering),
    flush,
    split: end,
    isHolding: () => held.contents->Option.isSome,
  }
}
