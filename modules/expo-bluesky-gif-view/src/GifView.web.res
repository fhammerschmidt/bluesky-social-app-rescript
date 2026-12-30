module Video = Bindings.BrowserVideo

let prefetchAsync = async (_sources: array<string>) =>
  Bindings.JsValue.consoleWarn("prefetchAsync is not supported on web")

@react.componentWithProps
let make = (
  {?sources, ?source, ?autoplay, ?accessibilityLabel, ?style, ?ref} as props: GifViewTypes.props,
) => {
  let videoRef = React.useRef(Nullable.null)
  let loaded = React.useRef(false)
  let latest = React.useRef(props)
  let previousAutoplay = React.useRef(autoplay)
  let handle = React.useMemo0((): GifViewTypes.handle => {
    // Browser autoplay blocks are benign, but other raw rejections propagate.
    let playAsync = Bindings.NativeControl.createAwaitGuard(
      () =>
        switch videoRef.current {
        | Nullable.Value(video) =>
          switch Video.play(video) {
          | Some(pending) => pending
          | None => Promise.resolve()
          }
        | _ => Promise.resolve()
        },
      () => (),
      reason =>
        if !Bindings.BrowserSharing.isNotAllowedError(reason) {
          JsExn.throw(reason)
        },
    )
    let pauseAsync = async () =>
      switch videoRef.current {
      | Nullable.Value(video) => Video.pause(video)
      | _ => ()
      }
    let toggleAsync = async () => {
      let paused = switch videoRef.current {
      | Nullable.Value(video) => Video.paused(video)
      | _ => false
      }
      if paused {
        await playAsync()
      } else {
        await pauseAsync()
      }
    }
    {playAsync, pauseAsync, toggleAsync}
  })
  Bindings.ReactState.useImperativeHandleRef(ref, () => handle, [handle])

  let firePlayerStateChangeEvent = React.useCallback0(() => {
    switch latest.current.onPlayerStateChange {
    | Some(callback) =>
      let isPlaying = switch videoRef.current {
      | Nullable.Value(video) => !Video.paused(video)
      | _ => true
      }
      callback({nativeEvent: {isPlaying, isLoaded: loaded.current}})
    | None => ()
    }
  })
  let onLoad = React.useCallback1(() => {
    if !loaded.current {
      loaded.current = true
      firePlayerStateChangeEvent()
    }
  }, [firePlayerStateChangeEvent])
  let onVisibilityChange = React.useCallback1(() => {
    // Safari pauses backgrounded videos. Resume once visible and autoplay is expected.
    if Video.visibilityState === "visible" && latest.current.autoplay->Option.getOr(false) {
      switch videoRef.current {
      | Nullable.Value(video) if Video.paused(video) => handle.playAsync()->ignore
      | _ => ()
      }
    }
  }, [handle])

  React.useLayoutEffectOnEveryRender(() => {
    latest.current = props
    if previousAutoplay.current !== autoplay {
      previousAutoplay.current = autoplay
      if autoplay->Option.getOr(false) {
        handle.playAsync()->ignore
      } else {
        handle.pauseAsync()->ignore
      }
    }
    None
  })
  React.useLayoutEffect0(() => {
    Video.addVisibilityListener(onVisibilityChange)
    Some(() => Video.removeVisibilityListener(onVisibilityChange))
  })

  let useSources = switch sources {
  | Some(values) => Array.length(values) > 0
  | None => false
  }
  let autoPlay = autoplay->Option.filter(value => value)
  <video
    src=?{if useSources {
      None
    } else {
      source
    }}
    ?autoPlay
    preload=?{autoPlay->Option.map(_ => "auto")}
    playsInline=true
    loop=true
    muted=true
    style=?{Bindings.NativeApi.StyleSheet.flattenCss(
      style->Option.getOr(Bindings.NativeStyle.Undefined),
    )}
    onCanPlay={Video.mediaHandler(onLoad)}
    onPlay={Video.mediaHandler(firePlayerStateChangeEvent)}
    onPause={Video.mediaHandler(firePlayerStateChangeEvent)}
    ariaLabel=?accessibilityLabel
    ref={Video.domRef(videoRef)}
  >
    {if useSources {
      sources
      ->Option.getOr([])
      ->Array.map(item => <source key={item.src} src={item.src} type_={item.format} />)
      ->React.array
    } else {
      React.null
    }}
  </video>
}

let \"GifView" = GifViewTypes.withPrefetch(React.memo(make), prefetchAsync)
