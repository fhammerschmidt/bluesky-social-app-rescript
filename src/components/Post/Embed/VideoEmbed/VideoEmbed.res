module Shared = VideoEmbedShared
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@module("#/env") external isAndroid: bool = "IS_ANDROID"

type props = Shared.props

type errorProps = {error: unknown, retry: unit => unit}

module VideoError = {
  let make = React.component(({retry}: errorProps) =>
    <Shared.FallbackContainer>
      <Shared.FallbackText>
        {Lingui.trans(
          Lingui.msg({
            message: "An error occurred while loading the video. Please try again later.",
          }),
        )}
      </Shared.FallbackText>
      <Shared.FallbackRetry onPress=retry />
    </Shared.FallbackContainer>
  )
}

module InnerWrapper = {
  let make = React.component((props: props) => {
    let embed = props.embed
    let post = props->Shared.postValue
    let l = Lingui.useLingui().translate
    let ax = PostUi.useAnalytics()
    let binding = Shared.useVideoWatchBinding()
    let duration = React.useRef(None)
    let playerRef = React.useRef(Nullable.null)
    let (status, setStatus) = Bindings.ReactState.useVariantState(
      (#pending: [#playing | #paused | #pending]),
    )
    let (isLoading, setIsLoading) = Bindings.ReactState.useBoolState(false)
    let (isActive, setIsActive) = Bindings.ReactState.useBoolState(false)
    let showSpinner = UseThrottledValue.useThrottledValue(isActive && isLoading, 100.0)
    let telemetryRef: React.ref<Null.t<PlaybackTelemetry.telemetry>> = React.useRef(Null.null)
    let impressionTracked = React.useRef(false)
    let playbackStartTracked = React.useRef(false)
    let (tracker, _) = React.useState(() =>
      Shared.createTracker(ax, post, embed, binding, duration, () => Shared.presentation(embed))
    )
    let isAppActive = React.useRef(Shared.getCurrentState() == #active)
    let isFullscreen = React.useRef(false)
    let updateForeground = () =>
      tracker.setForeground(isAppActive.current || (isAndroid && isFullscreen.current))
    Shared.useOnAppStateChange(state => {
      isAppActive.current = state == #active
      updateForeground()
    })
    React.useEffect2(() => {
      tracker.rebind(binding)
      None
    }, (tracker, binding))
    React.useEffect1(() => Some(
      () => {
        telemetryRef.current->Null.toOption->Option.forEach(telemetry => telemetry.deactivated())
        tracker.flush(#unmounted)
      },
    ), [tracker])
    let showOverlay = !isActive || isLoading || status == #paused && !isActive || status == #pending
    if !isActive && status != #pending {
      setStatus(#pending)
    }
    let togglePlayback = () =>
      playerRef.current
      ->Nullable.toOption
      ->Option.forEach(handle => handle.VideoEmbedInnerNative.togglePlayback())
    let gif = Shared.isGif(embed)
    <>
      <VideoEmbedInnerNative
        embed
        setStatus={s => {
          setStatus(s :> [#playing | #paused | #pending])
          tracker.setPlaying(s == #playing)
          if s == #playing {
            telemetryRef.current->Null.toOption->Option.forEach(telemetry => telemetry.playing())
          }
        }}
        setIsLoading={loading => {
          setIsLoading(loading)
          tracker.setBuffering(loading)
          if !loading {
            telemetryRef.current->Null.toOption->Option.forEach(telemetry => telemetry.ready())
          }
        }}
        setIsActive={active => {
          setIsActive(active)
          tracker.setActive(active)
          if active {
            if !impressionTracked.current {
              impressionTracked.current = true
              Shared.impression(ax, post, Shared.presentation(embed))
            }
            let telemetry = switch telemetryRef.current {
            | Null.Value(value) => value
            | Null =>
              let telemetry = PlaybackTelemetry.createPlaybackTelemetry({
                surface: #feed,
                presentation: Shared.presentation(embed),
              })
              telemetryRef.current = Null.Value(telemetry)
              telemetry
            }
            PlaybackTelemetry.activate(telemetry)
          } else {
            telemetryRef.current
            ->Null.toOption
            ->Option.forEach(telemetry => telemetry.deactivated())
          }
        }}
        onPlaybackStart={autoplay => {
          if !playbackStartTracked.current {
            playbackStartTracked.current = true
            Shared.playbackStart(ax, post, Shared.presentation(embed), autoplay)
          }
        }}
        onPlaybackProgress={(progressSeconds, durationSeconds) => {
          if Option.isSome(durationSeconds) {
            duration.current = durationSeconds
          }
          tracker.observeProgress(progressSeconds)
        }}
        onPlaybackModeChange={mode => {
          tracker.setMode(mode)
          mode.fullscreen->Option.forEach(fullscreen => {
            isFullscreen.current = fullscreen
            updateForeground()
          })
        }}
        onError={error => {
          tracker.flush(#error)
          telemetryRef.current
          ->Null.toOption
          ->Option.forEach(telemetry => telemetry.error(Bindings.JsValue.toUnknown(error)))
          Shared.failed(ax, embed, "PlayerError", error)
        }}
        ref={Bindings.ReactRef.Object(playerRef)}
      />
      <Bindings.ExpoImage.VideoBackground
        source={{uri: embed->RescriptAtproto.VideoView.thumbnail}}
        accessibilityIgnoresInvertColors=true
        style={Style.Array([
          RescriptUi.absolute,
          RescriptUi.inset0,
          Style.Object(dict{"backgroundColor": Bindings.JsValue.toUnknown("transparent")}),
          RescriptUi.platformMobileStyle({
            android: Style.Object(
              dict{"display": Bindings.JsValue.toUnknown(showOverlay ? "flex" : "none")},
            ),
            ios: Style.Object(dict{"zIndex": Bindings.JsValue.toUnknown(showOverlay ? 1 : -1)}),
          }),
        ])}
        cachePolicy=#"memory-disk"
      >
        {if showOverlay {
          if gif {
            <GifPresentationControls
              onPress=togglePlayback
              isPlaying=false
              isLoading=showSpinner
              altText=?{embed->RescriptAtproto.VideoView.alt}
            />
          } else {
            <VideoEmbedUi.PlayButton
              style={Style.Array([
                RescriptUi.flex1,
                RescriptUi.alignCenter,
                RescriptUi.justifyCenter,
              ])}
              onPress=togglePlayback
              label={l(Lingui.msg({message: "Play video"}))}
            >
              {if showSpinner {
                <Bindings.NativeView
                  style={Style.Array([RescriptUi.alignCenter, RescriptUi.justifyCenter])}
                >
                  <Bindings.NativeControls.BareActivityIndicator size=#large color="white" />
                </Bindings.NativeView>
              } else {
                <PlayButtonIcon />
              }}
            </VideoEmbedUi.PlayButton>
          }
        } else {
          Bindings.ReactElements.falseNode
        }}
      </Bindings.ExpoImage.VideoBackground>
    </>
  })
}

let \"VideoEmbed" = React.component((props: props) => {
  let (key, setKey) = Bindings.ReactState.useFloatState(0.0)
  let renderError = React.useCallback1(
    error => <VideoError error retry={() => setKey(key + 1.0)} />,
    [key],
  )
  let constrained = props.embed->Shared.aspectRatio->Shared.constrainedAspect
  <Bindings.NativeView style={Style.Array([RescriptUi.ptXs])}>
    <AutoSizedImage.Constrained aspectRatio=constrained minMobileAspectRatio={14.0 / 9.0}>
      <Shared.ErrorBoundary key={Bindings.JsValue.toString(key)} renderError>
        <InnerWrapper
          key={Shared.mediaKey(props)} embed=props.embed post=?{props->Shared.postValue}
        />
      </Shared.ErrorBoundary>
    </AutoSizedImage.Constrained>
  </Bindings.NativeView>
})

let make = \"VideoEmbed"
