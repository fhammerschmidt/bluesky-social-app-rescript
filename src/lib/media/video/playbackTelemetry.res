type surface = [#feed | #immersiveFeed]
type presentation = [#video | #gif]
type playback = {surface: surface, presentation: presentation}
type activation = {preloaded?: bool}
type baseAttributes = {surface: surface, presentation: presentation}
type preloadedAttributes = {surface: surface, presentation: presentation, preloaded: bool}
@get external preloaded: activation => bool = "preloaded"

type telemetry = {
  activated: Nullable.t<activation> => unit,
  ready: unit => unit,
  playing: unit => unit,
  error: unknown => unit,
  deactivated: unit => unit,
}

// Sentry root span for each active playback window; no analytics events.
let createPlaybackTelemetry = (playback: playback): telemetry => {
  let surface = playback.surface
  let presentation = playback.presentation
  let span = ref(None)
  let activatedAt = ref(0.)
  let sawReady = ref(false)
  let sawPlaying = ref(false)
  let end = outcome =>
    switch span.contents {
    | Some(current) if Bindings.JsValue.isTruthy(current) =>
      SentrySpan.setAttribute(current, "outcome", outcome)
      SentrySpan.end(current)
      span := None
    | _ => ()
    }
  {
    activated: opts => {
      switch span.contents {
      | Some(current) if Bindings.JsValue.isTruthy(current) => ()
      | _ =>
        activatedAt := Date.now()
        sawReady := false
        sawPlaying := false
        span :=
          switch opts {
          | Nullable.Value(opts) if Option.isSome(opts.preloaded) =>
            let attributes: preloadedAttributes = {
              surface,
              presentation,
              preloaded: preloaded(opts),
            }
            SentrySpan.inactiveOptional({name: "video.playback", op: "video.playback", attributes})
          | _ =>
            let attributes: baseAttributes = {surface, presentation}
            SentrySpan.inactiveOptional({name: "video.playback", op: "video.playback", attributes})
          }
      }
    },
    ready: () =>
      switch span.contents {
      | Some(current) if Bindings.JsValue.isTruthy(current) && !sawReady.contents =>
        sawReady := true
        SentrySpan.setAttribute(current, "timeToReadyMs", Date.now() - activatedAt.contents)
      | _ => ()
      },
    playing: () =>
      switch span.contents {
      | Some(current) if Bindings.JsValue.isTruthy(current) && !sawPlaying.contents =>
        sawPlaying := true
        SentrySpan.setAttribute(current, "timeToFirstPlayMs", Date.now() - activatedAt.contents)
      | _ => ()
      },
    error: error =>
      switch span.contents {
      | Some(current) if Bindings.JsValue.isTruthy(current) =>
        SentrySpan.setAttribute(
          current,
          "errorMessage",
          Bindings.JsValue.toString(error)->String.slice(~start=0, ~end=256),
        )
        end(#error)
      | _ => ()
      },
    deactivated: () => end(#ok),
  }
}

@send external activate: telemetry => unit = "activated"
