module Hls = Bindings.Hls
module Video = Bindings.BrowserVideo
module JsValue = Bindings.JsValue
module State = Bindings.ReactState

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

type props = {
  playlist: string,
  setHasSubtitleTrack: bool => unit,
  setError: JsError.t => unit,
  videoRef: React.ref<Nullable.t<Video.element>>,
  setHlsLoading: bool => unit,
}

type result = {
  hlsRef: React.ref<Nullable.t<Hls.instance>>,
  loop: bool,
  updateCuePositions: option<bool> => unit,
}

// hls.js can report support for other codecs when the H.264/AAC used by
// Bluesky is absent. Probe the actual constructor using its own lookup order.
let canPlayBskyVideoCodecs = () => {
  if typeof(Video.globalSelf) == #undefined {
    false
  } else {
    let globalSelf = Video.globalSelf
    let managed = Video.managedMediaSource(globalSelf)
    let mediaSource = if JsValue.isTruthy(managed) {
      managed
    } else {
      let standard = Video.mediaSource(globalSelf)
      JsValue.isTruthy(standard) ? standard : Video.webKitMediaSource(globalSelf)
    }
    switch mediaSource {
    | Some(source)
      if JsValue.isTruthy(source) && typeof(Video.isTypeSupportedValue(source)) == #function =>
      Video.isTypeSupported(source, `video/mp4; codecs="avc1.42E01E"`) &&
      Video.isTypeSupported(source, `audio/mp4; codecs="mp4a.40.2"`)
    | _ => false
    }
  }
}

let flushFragment = (constructor, hls, fragment) => {
  Hls.trigger(
    hls,
    Hls.events(constructor).bufferFlushing,
    {startOffset: Hls.fragmentStart(fragment), endOffset: Hls.fragmentEnd(fragment), kind: #video},
  )
  Hls.trigger(
    hls,
    Hls.events(constructor).bufferFlushing,
    {startOffset: Hls.fragmentStart(fragment), endOffset: Hls.fragmentEnd(fragment), kind: #audio},
  )
}

let reportFatalError = (
  data,
  videoRef: React.ref<Nullable.t<Video.element>>,
  hlsRef: React.ref<Nullable.t<Hls.instance>>,
  hls,
  playlist,
) => {
  let video = videoRef.current->Nullable.toOption
  let mediaError = video->Option.flatMap(video => Video.error(video)->Nullable.toOption)
  let cause = Hls.error(data)
  VideoWebErrors.fatal({
    detail: Hls.details(data),
    kind: Hls.errorKind(data),
    cause,
    diagnostics: {
      hlsError: {
        detail: Hls.details(data),
        kind: Hls.errorKind(data),
        sourceBufferName: Hls.sourceBufferName(data),
        parent: Hls.parent(data),
        reason: Hls.reason(data),
        errorName: Hls.errorName(cause),
        errorCode: Hls.errorCode(cause),
      },
      fragment: switch Hls.errorFragment(data) {
      | Some(fragment) if JsValue.isTruthy(fragment) =>
        Some({
          sn: Hls.fragmentNumber(fragment),
          level: Hls.fragmentLevel(fragment),
          kind: Hls.fragmentKind(fragment),
          start: Hls.fragmentStart(fragment),
          duration: Hls.fragmentDuration(fragment),
          cc: Hls.fragmentCc(fragment),
        })
      | _ => None
      },
      media: video->Option.map(video => {
        VideoWebErrors.errorCode: mediaError->Option.map(Video.errorCode),
        errorMessage: mediaError->Option.map(Video.errorMessage),
        readyState: Video.readyState(video),
        networkState: Video.networkState(video),
        currentTime: Video.currentTime(video),
        paused: Video.paused(video),
        ended: Video.ended(video),
        seeking: Video.seeking(video),
      }),
      lifecycle: {
        documentVisibility: Video.visibilityState,
        hlsIsCurrent: hlsRef.current === Nullable.make(hls),
      },
      playlist,
    },
  })
}

let useHLS = ({playlist, setHasSubtitleTrack, setError, videoRef, setHlsLoading}: props) => {
  let (constructor, setConstructor) = State.useEmptyFunctionState()
  React.useEffect2(() => {
    let cancelled = ref(false)
    setHlsLoading(true)
    LoadHls.loadHls()
    ->Bindings.JsPromise.thenWithRejection(
      loaded => {
        if !cancelled.contents {
          setConstructor(() => loaded)
          setHlsLoading(false)
        }
      },
      reason => {
        if !cancelled.contents {
          setHlsLoading(false)
          let error = switch reason {
          | Bindings.JsPromise.Error(error) => error
          | _ => Bindings.JsPromise.errorWithCause("Failed to load video player", {cause: reason})
          }
          setError(error)
        }
      },
    )
    ->ignore
    Some(() => cancelled := true)
  }, (setError, setHlsLoading))
  let hlsRef = React.useRef(Nullable.undefined)
  let controlsVisibleRef = React.useRef(false)

  // Percentage-based line values grow wrapped subtitles upwards rather than
  // off-screen; keep the latest visibility state for newly loaded cues.
  let updateCuePositions = React.useCallback1(controlsVisible => {
    controlsVisible
    ->Nullable.fromOption
    ->Nullable.toOption
    ->Option.forEach(v => controlsVisibleRef.current = v)
    let line = controlsVisibleRef.current ? 70. : 85.
    switch videoRef.current->Nullable.toOption {
    | None => ()
    | Some(video) =>
      let i = ref(0)
      while i.contents < Video.trackCount(Video.textTracks(video)) {
        let track = Video.trackAt(Video.textTracks(video), i.contents)
        switch Video.cues(track)->Nullable.toOption {
        | Some(cues) =>
          let j = ref(0)
          while j.contents < Video.cueCount(cues) {
            let cue = Video.cueAt(cues, j.contents)
            Video.setSnapToLines(cue, false)
            Video.setLine(cue, line)
            j := j.contents + 1
          }
        | None => ()
        }

        // Toggle active track mode to force the browser to rerender cues.
        if Video.mode(track) == #showing {
          Video.setMode(track, #hidden)
          Video.setMode(track, #showing)
        }
        i := i.contents + 1
      }
    }
  }, [videoRef])
  let (lowQualityFragments, setLowQualityFragments) = State.ArrayUpdate.useState([])

  // Flush both audio and video when switching to a higher bitrate, except the
  // currently active/nearby fragment. Preserve native fragment object identity.
  let handleFragChange = useNonReactiveCallback((_event, {Hls.frag: frag}) => {
    switch (constructor, hlsRef.current->Nullable.toOption) {
    | (Some(constructor), Some(hls)) if Hls.nextAutoLevel(hls) > 0. =>
      let flushed = []
      for lowQualityFragment of lowQualityFragments {
        if Math.abs(Hls.fragmentStart(frag) - Hls.fragmentStart(lowQualityFragment)) < 0.1 {
          continue
        }
        flushFragment(constructor, hls, lowQualityFragment)
        flushed->Array.push(lowQualityFragment)->ignore
      }
      setLowQualityFragments(
        State.ArrayUpdate.Modify(
          previous => previous->Array.filter(f => !(flushed->Array.includes(f))),
        ),
      )
    | _ => ()
    }
  })
  let onSubtitleFragProcessed = React.useEffectEvent(() => updateCuePositions(None))
  React.useEffect6(() => {
    switch (videoRef.current->Nullable.toOption, constructor) {
    | (Some(video), Some(constructor)) =>
      if !Hls.isSupported(constructor) || !canPlayBskyVideoCodecs() {
        Bindings.NativeControl.raiseReason(VideoWebErrors.unsupported())
      }
      let latestEstimate = BandwidthEstimate.get()
      let hls = Hls.construct(
        constructor,
        [
          {
            maxMaxBufferLength: 10.,
            startLevel: latestEstimate->Option.isNone
              ? -1
              : Hls.defaultConfig(constructor).startLevel,
          },
        ],
      )
      hlsRef.current = Nullable.make(hls)
      latestEstimate->Option.forEach(estimate => Hls.setBandwidthEstimate(hls, estimate))
      Hls.attachMedia(hls, video)
      Hls.loadSource(hls, playlist)
      let events = Hls.events(constructor)
      Hls.onSimple(hls, events.fragLoaded, () => BandwidthEstimate.set(Hls.bandwidthEstimate(hls)))
      Hls.on(hls, events.subtitleTracksUpdated, (_event, data) => {
        if data.subtitleTracks->Array.length > 0 {
          setHasSubtitleTrack(true)
        }
      })
      Hls.onSimple(hls, events.subtitleFragProcessed, () => onSubtitleFragProcessed())
      Hls.on(hls, events.fragBuffered, (_event, {Hls.frag: frag}) => {
        if Hls.fragmentLevel(frag) == 0 {
          setLowQualityFragments(
            State.ArrayUpdate.Modify(previous => previous->Array.concat([frag])),
          )
        }
      })
      Hls.on(hls, events.error, (_event, data) => {
        if Hls.fatal(data) {
          if (
            Hls.details(data) == "manifestLoadError" &&
              Hls.response(data)->Nullable.toOption->Option.map(Hls.responseCode) === Some(404)
          ) {
            setError(VideoWebErrors.notFound())
          } else {
            setError(reportFatalError(data, videoRef, hlsRef, hls, playlist))
          }
        } else {
          Hls.logError(Hls.error(data))
        }
      })
      Hls.on(hls, events.fragChanged, handleFragChange)
      Some(
        () => {
          hlsRef.current = Nullable.undefined
          Hls.detachMedia(hls)
          Hls.destroy(hls)
        },
      )
    | _ => None
    }
  }, (playlist, setError, setHasSubtitleTrack, videoRef, handleFragChange, constructor))

  let flushOnLoop = useNonReactiveCallback(() => {
    switch (constructor, hlsRef.current->Nullable.toOption) {
    | (Some(constructor), Some(hls))
      if Hls.nextAutoLevel(hls) > 0. && lowQualityFragments->Array.length == 1 =>
      let fragment = lowQualityFragments->Array.getUnsafe(0)

      // A single starting segment cannot be flushed by FRAG_CHANGED while it
      // is playing, so the loop event handles it explicitly.
      if Hls.fragmentStart(fragment) == 0. {
        flushFragment(constructor, hls, fragment)
        setLowQualityFragments(State.ArrayUpdate.Set([]))
      }
    | _ => ()
    }
  })
  let hasLowQualityFragmentAtStart =
    lowQualityFragments->Array.some(frag => Hls.fragmentStart(frag) == 0.)
  React.useEffect3(() => {
    switch videoRef.current->Nullable.toOption {
    | Some(video) if hasLowQualityFragmentAtStart =>
      let abortController = Bindings.Abort.make()
      Video.addListener(
        video,
        #ended,
        () => {
          flushOnLoop()
          Video.setCurrentTime(video, 0.)
          switch Video.play(video) {
          | Some(pending) if JsValue.isTruthy(pending) =>
            pending->Bindings.JsPromise.catchRaw(_ => ())->ignore
          | _ => ()
          }
        },
        {signal: Bindings.Abort.signal(abortController)},
      )
      Some(() => Bindings.Abort.abort(abortController))
    | _ => None
    }
  }, (videoRef, flushOnLoop, hasLowQualityFragmentAtStart))
  {hlsRef, loop: !hasLowQualityFragmentAtStart, updateCuePositions}
}
