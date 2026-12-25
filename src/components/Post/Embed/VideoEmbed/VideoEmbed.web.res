module Shared = VideoEmbedShared
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = Shared.props
let noopPosition = (_: float) => ()
let minCardWidth = 280.0

module VideoError = {
  type props = {embed: RescriptAtproto.VideoView.t, error: unknown, retry: unit => unit}

  let make = React.component(({embed, error, retry}: props) => {
    let l = Lingui.useLingui().translate
    let ax = PostUi.useAnalytics()
    let reason = VideoWebErrors.viewReason(error)
    let (showRetryButton, text, errorClass) = switch reason {
    | VideoWebErrors.NotFound(_) => (
        true,
        l(Lingui.msg({message: "Video not found."})),
        "VideoNotFoundError",
      )
    | Unsupported(_) => (
        false,
        l(
          Lingui.msg({
            message: "This video can’t be played on your device. Your browser or system may be missing the required video codecs (H.264/AAC).",
          }),
        ),
        "HLSUnsupportedError",
      )
    | _ =>
      let text = l(
        Lingui.msg({message: "An error occurred while loading the video. Please try again."}),
      )
      let errorClass = switch reason {
      | Fatal(error) => VideoWebErrors.detail(error)
      | Error(error) =>
        let name = JsError.name(error)
        Bindings.JsValue.isTruthy(name) ? name : "Error"
      | _ => "Unknown"
      }
      (true, text, errorClass)
    }
    let errorMessage = switch reason {
    | NotFound(error) => JsError.message(error :> JsError.t)
    | Unsupported(error) => JsError.message(error :> JsError.t)
    | Fatal(error) => JsError.message(error :> JsError.t)
    | Error(error) => JsError.message(error)
    | _ => Bindings.JsValue.toString(error)
    }
    let presentation = Shared.presentation(embed)
    let playlist = embed->RescriptAtproto.VideoView.playlist
    let fired = React.useRef(false)
    React.useEffect5(() => {
      if !fired.current {
        fired.current = true
        Shared.failureMetric(
          ax,
          {
            surface: #feed,
            presentation,
            errorClass,
            errorMessage: errorMessage->String.slice(~start=0, ~end=256),
            playlist,
          },
        )
      }
      None
    }, (ax, presentation, playlist, errorClass, errorMessage))
    <Shared.FallbackContainer>
      <Shared.FallbackText>{React.string(text)}</Shared.FallbackText>
      {showRetryButton ? <Shared.FallbackRetry onPress=retry /> : Bindings.ReactElements.falseNode}
    </Shared.FallbackContainer>
  })
}

module VideoEmbedInner = {
  let make = React.component((props: props) => {
    let embed = props.embed
    let post = props->Shared.postValue
    let theme = RescriptUi.useTheme()
    let elementRef = React.useRef(Nullable.null)
    let {
      active: activeFromContext,
      setActive,
      sendPosition,
      currentActiveView,
    } = ActiveVideoWebContext.useActiveVideoWeb()
    let (onScreen, setOnScreen) = Bindings.ReactState.useBoolState(false)
    let (meaningfullyVisible, setMeaningfullyVisible) = Bindings.ReactState.useBoolState(false)
    let (isFullscreen, _) = UseFullscreen.useFullscreen(None)
    let lastKnownTime = React.useRef(None)
    let impressionTracked = React.useRef(false)
    let playbackStartTracked = React.useRef(false)
    let ax = PostUi.useAnalytics()
    let binding = Shared.useVideoWatchBinding()
    let duration = React.useRef(None)
    let gif = Shared.isGif(embed)
    let presentation = Shared.presentation(embed)
    let active = gif || activeFromContext
    let (tracker, _) = React.useState(() =>
      Shared.createTracker(ax, post, embed, binding, duration, () => presentation)
    )
    Shared.useOnAppStateChange(state => tracker.setForeground(state == #active))
    React.useEffect3(() => {
      tracker.setActive(active && onScreen)
      None
    }, (active, tracker, onScreen))
    React.useEffect2(() => {
      tracker.rebind(binding)
      None
    }, (tracker, binding))
    React.useEffect1(() => Some(() => tracker.flush(#unmounted)), [tracker])
    React.useEffect5(() => {
      if meaningfullyVisible && !impressionTracked.current {
        impressionTracked.current = true
        Shared.impression(ax, post, presentation)
      }
      None
    }, (ax, gif, meaningfullyVisible, Shared.authorDid(post), Shared.uri(post)))
    React.useEffect3(() => {
      switch elementRef.current->Nullable.toOption {
      | Some(element) if !isFullscreen =>
        let observer = Bindings.IntersectionObserver.makeViewport(
          entries => {
            switch entries->Array.get(0) {
            | Some(entry) =>
              setOnScreen(entry.isIntersecting)
              setMeaningfullyVisible(entry.isIntersecting && entry.intersectionRatio >= 0.5)
              if !gif {
                sendPosition(entry.boundingClientRect.y + entry.boundingClientRect.height / 2.0)
              }
            | None => ()
            }
          },
          {threshold: 0.5},
        )
        Bindings.IntersectionObserver.observeDom(observer, element)
        Some(() => Bindings.IntersectionObserver.disconnect(observer))
      | _ => None
      }
    }, (sendPosition, isFullscreen, gif))
    let (key, setKey) = Bindings.ReactState.useFloatState(0.0)
    let renderError = React.useCallback2(
      error => <VideoError embed error retry={() => setKey(key + 1.0)} />,
      (key, embed),
    )
    let getErrorMetadata = React.useCallback0(error => VideoWebErrors.metadata(error))
    let aspect = Shared.aspectRatio(embed)
    let constrained = Shared.constrainedAspect(aspect)
    let (containerWidth, setContainerWidth) = Bindings.ReactState.useFloatState(0.0)
    let cardWidth = containerWidth * Math.min(aspect->Option.getOr(1.0), 1.0)
    let fullBleed =
      Option.isNone(aspect) ||
      aspect->Option.getOr(1.0) < 0.5 ||
      (containerWidth > 0.0 && cardWidth < minCardWidth)
    let thumbnail = embed->RescriptAtproto.VideoView.thumbnail
    let image = `url(${Bindings.JsValue.toString(thumbnail)})`
    let contents =
      <div
        ref={ReactDOM.Ref.domRef(elementRef)}
        style={ReactDOM.Style.unsafeAddStyle(
          {
            display: "flex",
            cursor: "default",
            position: "relative",
            backgroundColor: theme.palette->RescriptUi.black,
            backgroundImage: image,
            backgroundSize: "contain",
            backgroundPosition: "center",
            backgroundRepeat: "no-repeat",
          },
          {"flex": 1},
        )}
        onClick={ReactEvent.Mouse.stopPropagation}
      >
        {if !fullBleed {
          Bindings.ReactElements.falseNode
        } else {
          switch thumbnail {
          | Some(thumbnail) if Bindings.JsValue.isTruthy(thumbnail) =>
            <>
              <div
                ariaHidden=true
                style={ReactDOM.Style.unsafeAddStyle(
                  {
                    position: "absolute",
                    backgroundImage: image,
                    backgroundSize: "cover",
                    backgroundPosition: "center",
                    filter: "blur(32px)",
                    transform: "scale(1.2)",
                  },
                  {"inset": 0},
                )}
              />
              <div
                ariaHidden=true
                style={ReactDOM.Style.unsafeAddStyle(
                  {
                    position: "absolute",
                    backgroundImage: image,
                    backgroundSize: "contain",
                    backgroundPosition: "center",
                    backgroundRepeat: "no-repeat",
                  },
                  {"inset": 0},
                )}
              />
            </>
          | Some(value) => React.string(value)
          | None => Bindings.ReactElements.undefined
          }
        }}
        <Shared.ErrorBoundary key={Bindings.JsValue.toString(key)} renderError getErrorMetadata>
          <VideoViewport.NearScreen>
            <VideoEmbedInnerWeb
              embed
              active
              setActive
              onScreen
              lastKnownTime
              onPlaybackStart={autoplay => {
                if !playbackStartTracked.current {
                  playbackStartTracked.current = true
                  Shared.playbackStart(ax, post, presentation, autoplay)
                }
              }}
              onPlaybackProgress={(progressSeconds, durationSeconds) => {
                duration.current = Some(durationSeconds)
                tracker.observeProgress(progressSeconds)
              }}
              onPlaybackModeChange={mode => tracker.setMode(mode)}
              onPlaybackStateChange={state => {
                tracker.setBuffering(state == #buffering)
                tracker.setPlaying(state == #playing)
              }}
              onPlaybackEnd={() => tracker.flush(#ended)}
            />
          </VideoViewport.NearScreen>
        </Shared.ErrorBoundary>
      </div>
    <Bindings.NativeView.LayoutWithStyle
      style={Style.Array([RescriptUi.ptXs])}
      onLayout={e => setContainerWidth(e.nativeEvent["layout"].width)}
    >
      <VideoViewport.Observer
        sendPosition={gif ? noopPosition : sendPosition}
        isAnyViewActive={currentActiveView !== Null.null}
      >
        <AutoSizedImage.Constrained
          fullBleed aspectRatio=constrained minMobileAspectRatio={14.0 / 9.0}
        >
          {contents}
          <MediaInsetBorder />
        </AutoSizedImage.Constrained>
      </VideoViewport.Observer>
    </Bindings.NativeView.LayoutWithStyle>
  })
}

let \"VideoEmbed" = React.component((props: props) => {
  let key = Shared.mediaKey(props)
  // React development JSX defines its key warning on the passed props object.
  // The original JSX spread creates a fresh object rather than passing frozen props.
  React.jsxKeyed(VideoEmbedInner.make, {...props, embed: props.embed}, ~key, ())
})

let make = \"VideoEmbed"
