module Video = Bindings.BlueskyVideo
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui

type handle = {togglePlayback: unit => unit}

type props = {
  ref: Bindings.ReactRef.t<handle>,
  embed: RescriptAtproto.VideoView.t,
  setStatus: Video.status => unit,
  setIsLoading: bool => unit,
  setIsActive: bool => unit,
  onPlaybackStart: bool => unit,
  onPlaybackProgress: (float, option<float>) => unit,
  onPlaybackModeChange?: VideoFeedFeedback.partialMode => unit,
  onError?: string => unit,
}

module ControlButton = {
  type props = {
    onPress: unit => unit,
    children: React.element,
    label: string,
    accessibilityHint: string,
    style?: Style.t,
  }

  let \"VideoControlButton" = React.component((props: props) => {
    let {onPress, children, label, accessibilityHint} = props
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.roundedFull,
        RescriptUi.justifyCenter,
        Style.Object(
          dict{
            "backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.5)"),
            "paddingHorizontal": JsValue.toUnknown(4),
            "paddingVertical": JsValue.toUnknown(4),
            "bottom": JsValue.toUnknown(6),
            "minHeight": JsValue.toUnknown(21),
            "minWidth": JsValue.toUnknown(21),
          },
        ),
        props.style->Option.getOr(Style.Undefined),
      ])}
    >
      <Bindings.NativePressable
        onPress
        style=RescriptUi.flex1
        accessibilityLabel=label
        accessibilityHint
        accessibilityRole=#button
        hitSlop=RescriptUi.hitSlop30
      >
        {children}
      </Bindings.NativePressable>
    </Bindings.NativeView>
  })

  let make = \"VideoControlButton"
}

module VideoPresentationControls = {
  type props = {
    enterFullscreen: unit => unit,
    toggleMuted: unit => unit,
    togglePlayback: unit => unit,
    timeRemaining: float,
    isPlaying: bool,
  }

  let \"VideoPresentationControls" = React.component((
    {enterFullscreen, toggleMuted, togglePlayback, timeRemaining, isPlaying}: props,
  ) => {
    let l = Lingui.useLingui().translate
    let t = RescriptUi.useTheme()
    let (muted, _) = VideoVolumeContext.useVideoMuteState()
    let showTime = !JsValue.globalIsNaN(timeRemaining)
    <Bindings.NativeView style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}>
      <Bindings.NativePressable
        onPress=enterFullscreen
        style=RescriptUi.flex1
        accessibilityLabel={l(Lingui.msg({message: "Video"}))}
        accessibilityHint={l(Lingui.msg({message: "Enters full screen"}))}
        accessibilityRole=#button
      />
      <ControlButton
        onPress=togglePlayback
        label={isPlaying ? l(Lingui.msg({message: "Pause"})) : l(Lingui.msg({message: "Play"}))}
        accessibilityHint={l(Lingui.msg({message: "Plays or pauses the video"}))}
        style={Style.Object(dict{"left": JsValue.toUnknown(6)})}
      >
        {React.jsx(
          isPlaying
            ? SvgIconPause.\"Pause_Filled_Corner0_Rounded"
            : SvgIconPlay.\"Play_Filled_Corner0_Rounded",
          dict{
            "width": JsValue.toUnknown(13),
            "fill": JsValue.toUnknown(t.palette->RescriptUi.white),
          },
        )}
      </ControlButton>
      {showTime
        ? <TimeIndicator
            time=timeRemaining style={Style.Object(dict{"left": JsValue.toUnknown(33)})}
          />
        : Bindings.ReactElements.falseNode}
      <ControlButton
        onPress=toggleMuted
        label={muted
          ? l(Lingui.msg({message: "Unmute", context: "video"}))
          : l(Lingui.msg({message: "Mute", context: "video"}))}
        accessibilityHint={l(Lingui.msg({message: "Toggles the sound"}))}
        style={Style.Object(dict{"right": JsValue.toUnknown(6)})}
      >
        {React.jsx(
          muted
            ? SvgIconMute.\"Mute_Stroke2_Corner0_Rounded"
            : SvgIconSpeaker.\"SpeakerVolumeFull_Stroke2_Corner0_Rounded",
          dict{
            "width": JsValue.toUnknown(13),
            "fill": JsValue.toUnknown(t.palette->RescriptUi.white),
          },
        )}
      </ControlButton>
    </Bindings.NativeView>
  })

  let make = \"VideoPresentationControls"
}

let \"VideoEmbedInnerNative" = React.component((props: props) => {
  let {
    ref: forwardedRef,
    embed,
    setStatus,
    setIsLoading,
    setIsActive,
    onPlaybackStart,
    onPlaybackProgress,
  } = props
  let onPlaybackModeChange = props.onPlaybackModeChange
  let onError = props.onError
  let l = Lingui.useLingui().translate
  let videoRef = React.useRef(Null.null)
  let autoplayDisabled = VideoEmbedUi.useAutoplayDisabled()
  let isWithinMessage = VideoEmbedUi.useIsWithinMessage()
  let (muted, setMuted) = VideoVolumeContext.useVideoMuteState()
  let reportDialogMetadata = ReportDialogMetadataContext.useReportDialogMetadataContext()
  let maxTimeRemainingSeconds = React.useRef(0.)
  let playbackStartTrackedRef = React.useRef(false)
  // Manual play is not autoplay. Mute/fullscreen state is the native player's.
  let userStartedPlaybackRef = React.useRef(false)
  let fullscreenRef = React.useRef(false)
  let (isPlaying, setIsPlaying) = Bindings.ReactState.useBoolState(false)
  let (timeRemaining, setTimeRemaining) = Bindings.ReactState.useFloatState(0.)
  let (error, setError) = Bindings.ReactState.useEmptyStringState()
  let togglePlayback = () => {
    if !isPlaying {
      userStartedPlaybackRef.current = true
    }
    switch videoRef.current {
    | Null.Value(player) => Video.togglePlayback(player)
    | Null => ()
    }
  }
  // The original handle follows the current render's playback closure.
  Bindings.ReactState.useImperativeHandleEveryRenderRef(forwardedRef, () => {
    togglePlayback: togglePlayback,
  })
  switch error {
  | Some(error) if JsValue.isTruthy(error) => JsError.throwWithMessage(error)
  | _ => ()
  }
  let isGif = embed->RescriptAtproto.VideoView.presentation === Some("gif")
  let autoplay = !autoplayDisabled && !isWithinMessage
  let beginMuted = isGif || (autoplayDisabled ? false : muted)
  let mutedRef = React.useRef(beginMuted)
  let alt = embed->RescriptAtproto.VideoView.alt
  <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.relative])}>
    <Video
      url={embed->RescriptAtproto.VideoView.playlist}
      autoplay
      beginMuted
      style={Style.Array([RescriptUi.roundedSm])}
      onActiveChange={e => setIsActive(e.nativeEvent.isActive)}
      onLoadingChange={e => setIsLoading(e.nativeEvent.isLoading)}
      onMutedChange={e => {
        mutedRef.current = e.nativeEvent.isMuted
        onPlaybackModeChange->Option.forEach(f => f({muted: e.nativeEvent.isMuted}))
        if !isGif {
          setMuted(Bindings.ReactState.BoolUpdate.Set(e.nativeEvent.isMuted))
        }
      }}
      onFullscreenChange={e => {
        fullscreenRef.current = e.nativeEvent.isFullscreen
        onPlaybackModeChange->Option.forEach(f => f({fullscreen: e.nativeEvent.isFullscreen}))
      }}
      onStatusChange={e => {
        if e.nativeEvent.status === #playing {
          onPlaybackModeChange->Option.forEach(f =>
            f({
              autoplay: !userStartedPlaybackRef.current,
              muted: mutedRef.current,
              fullscreen: fullscreenRef.current,
            })
          )
          userStartedPlaybackRef.current = false
        }
        setStatus(e.nativeEvent.status)
        setIsPlaying(e.nativeEvent.status === #playing)
      }}
      onTimeRemainingChange={e => {
        let {timeRemaining, duration} = e.nativeEvent
        setTimeRemaining(timeRemaining)
        if JsValue.isFiniteNumber(timeRemaining) && timeRemaining >= 0. {
          maxTimeRemainingSeconds.current = Math.max(maxTimeRemainingSeconds.current, timeRemaining)
          if (
            !playbackStartTrackedRef.current &&
            VideoAnalytics.hasPlaybackStarted(maxTimeRemainingSeconds.current - timeRemaining)
          ) {
            playbackStartTrackedRef.current = true
            onPlaybackStart(autoplay)
          }
          onPlaybackProgress(
            Math.max(0., maxTimeRemainingSeconds.current - timeRemaining),
            duration,
          )
          if !isGif {
            switch reportDialogMetadata {
            | Null.Value(metadata) =>
              metadata.current.videoTimestampSeconds = Some(
                Math.max(0., maxTimeRemainingSeconds.current - timeRemaining),
              )
            | Null => ()
            }
          }
        }
      }}
      onError={e => {
        onError->Option.forEach(f => f(e.nativeEvent.error))
        setError(Some(e.nativeEvent.error))
      }}
      ref=videoRef
      accessibilityLabel={switch alt {
      | Some(alt) if JsValue.isTruthy(alt) =>
        l(Lingui.optionalTextMsgTag`Video: ${embed->RescriptAtproto.VideoView.alt}`)
      | _ => l(Lingui.msg({message: "Video"}))
      }}
      accessibilityHint=""
    />
    {isGif
      ? <GifPresentationControls onPress=togglePlayback isPlaying isLoading=false altText=?alt />
      : <>
          <VideoPresentationControls
            enterFullscreen={() => {
              switch videoRef.current {
              | Null.Value(player) => Video.enterFullscreen(player, true)
              | Null => ()
              }
            }}
            toggleMuted={() => {
              switch videoRef.current {
              | Null.Value(player) => Video.toggleMuted(player)
              | Null => ()
              }
            }}
            togglePlayback
            isPlaying
            timeRemaining
          />
          {switch alt {
          | Some(alt) if JsValue.isTruthy(alt) =>
            <VideoEmbedUi.AltBadge text=alt position=#"top-right" />
          | Some(alt) => React.string(alt)
          | None => Bindings.ReactElements.undefined
          }}
        </>}
    <MediaInsetBorder />
    <KeepAwake enabled=isPlaying />
  </Bindings.NativeView>
})

let make = \"VideoEmbedInnerNative"
