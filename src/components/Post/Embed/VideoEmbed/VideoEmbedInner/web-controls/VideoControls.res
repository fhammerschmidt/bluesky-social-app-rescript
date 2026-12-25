module Video = Bindings.BrowserVideo
module Browser = Bindings.BrowserNavigation
module Timer = Bindings.Timer
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
@module("#/env") external isFirefox: bool = "IS_WEB_FIREFOX"
@module("#/env") external isMobileIos: bool = "IS_WEB_MOBILE_IOS"
@module("#/env") external isTouchDevice: bool = "IS_WEB_TOUCH_DEVICE"

type props = {
  videoRef: React.ref<Nullable.t<Video.element>>,
  hlsRef: React.ref<Nullable.t<Bindings.Hls.instance>>,
  active: bool,
  setActive: unit => unit,
  focused: bool,
  setFocused: bool => unit,
  onScreen: bool,
  fullscreenRef: React.ref<Nullable.t<Browser.node>>,
  hlsLoading: bool,
  hasSubtitleTrack: bool,
  isGif: bool,
  altText?: string,
  updateCuePositions: option<bool> => unit,
}

let \"Controls" = React.component((props: props) => {
  let {
    videoRef,
    hlsRef,
    active,
    setActive,
    focused,
    setFocused,
    onScreen,
    fullscreenRef,
    hlsLoading,
    hasSubtitleTrack,
    isGif,
    updateCuePositions,
  } = props
  let {
    play,
    pause,
    playing,
    muted,
    changeMuted,
    togglePlayPause,
    currentTime,
    duration,
    buffering,
    error,
    canPlay,
  } = VideoElement.useVideoElement(videoRef)
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let subtitlesEnabled = VideoEmbedUi.useSubtitlesEnabled()
  let setSubtitlesEnabled = VideoEmbedUi.useSetSubtitlesEnabled()
  let {state: hovered, onIn: onHover, onOut: onEndHover} = UseInteractionState.useInteractionState()
  let (isFullscreen, toggleFullscreen) = UseFullscreen.useFullscreen(Some(fullscreenRef))
  let {state: hasFocus, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
  let (interactingViaKeypress, setInteractingViaKeypress) = Bindings.ReactState.useBoolState(false)
  let showSpinner = hlsLoading || buffering
  let {
    state: volumeHovered,
    onIn: onVolumeHover,
    onOut: onVolumeEndHover,
  } = UseInteractionState.useInteractionState()

  let onKeyDown = React.useCallback0((_event: ReactEvent.Keyboard.t) =>
    setInteractingViaKeypress(true)
  )
  React.useEffect1(() => {
    if interactingViaKeypress {
      Browser.addDocumentClick(() => setInteractingViaKeypress(false))
      Some(() => Browser.removeDocumentClick(() => setInteractingViaKeypress(false)))
    } else {
      None
    }
  }, [interactingViaKeypress])
  React.useEffect1(() => {
    if isFullscreen {
      Browser.documentElement->Browser.style->Browser.setScrollbarGutter("unset")
      Some(
        () =>
          Browser.documentElement
          ->Browser.style
          ->Browser.removeStyleProperty("scrollbar-gutter")
          ->ignore,
      )
    } else {
      None
    }
  }, [isFullscreen])
  // Pause and unfocus when another video is active.
  React.useEffect3(() => {
    if !active {
      pause()
      setFocused(false)
    }
    None
  }, (active, pause, setFocused))
  let isWithinMessage = VideoEmbedUi.useIsWithinMessage()
  let autoplayDisabled = VideoEmbedUi.useAutoplayDisabled() || isWithinMessage
  React.useEffect6(() => {
    if active {
      // GIFs play immediately, regular videos wait until on-screen.
      if onScreen || isGif {
        if !autoplayDisabled {
          play()
        }
      } else {
        pause()
      }
    }
    None
  }, (onScreen, pause, active, play, autoplayDisabled, isGif))
  // Focused players allow 30 seconds of buffering, unfocused 10 seconds.
  React.useEffect2(() => {
    hlsRef.current
    ->Nullable.toOption
    ->Option.forEach(
      hls => hls->Bindings.Hls.config->Bindings.Hls.setMaxMaxBufferLength(focused ? 30. : 10.),
    )
    None
  }, (hlsRef, focused))
  React.useEffect4(() => {
    hlsRef.current
    ->Nullable.toOption
    ->Option.forEach(
      hls =>
        Bindings.Hls.setSubtitleTrack(
          hls,
          hasSubtitleTrack && subtitlesEnabled && canPlay ? 0 : -1,
        ),
    )
    None
  }, (hasSubtitleTrack, subtitlesEnabled, hlsRef, canPlay))

  // Clicking any button should focus the player.
  let drawFocus = React.useCallback3(() => {
    if !active {
      setActive()
    }
    setFocused(true)
  }, (active, setActive, setFocused))
  let onPressEmptySpace = React.useCallback5(() => {
    if !focused {
      drawFocus()
      if autoplayDisabled {
        play()
      }
    } else {
      togglePlayPause()
    }
  }, (togglePlayPause, drawFocus, focused, autoplayDisabled, play))
  let onPressPlayPause = React.useCallback2(() => {
    drawFocus()
    togglePlayPause()
  }, (drawFocus, togglePlayPause))
  let onPressSubtitles = React.useCallback3(() => {
    drawFocus()
    setSubtitlesEnabled(!subtitlesEnabled)
  }, (drawFocus, setSubtitlesEnabled, subtitlesEnabled))
  let onPressFullscreen = React.useCallback2(() => {
    drawFocus()
    toggleFullscreen()
  }, (drawFocus, toggleFullscreen))
  let onSeek = React.useCallback1(time => {
    switch videoRef.current->Nullable.toOption {
    | None => ()
    | Some(video) =>
      // Firefox fastSeek can desynchronize video and audio.
      if JsValue.isTruthy(Video.fastSeekValue(video)) && !isFirefox {
        Video.fastSeek(video, time)
      } else {
        Video.setCurrentTime(video, time)
      }
    }
  }, [videoRef])
  let playStateBeforeSeekRef = React.useRef(false)
  let onSeekStart = React.useCallback3(() => {
    drawFocus()
    playStateBeforeSeekRef.current = playing
    pause()
  }, (playing, pause, drawFocus))
  let onSeekEnd = React.useCallback1(() => {
    if playStateBeforeSeekRef.current {
      play()
    }
  }, [play])
  let seekLeft = React.useCallback2(() => {
    switch videoRef.current->Nullable.toOption {
    | None => ()
    | Some(video) =>
      let currentTime = Video.currentTime(video)
      let duration = Video.duration(video)
      let duration = JsValue.isTruthy(duration) ? duration : 0.
      onSeek(Numbers.clamp(currentTime - 5., 0., duration))
    }
  }, (onSeek, videoRef))
  let seekRight = React.useCallback2(() => {
    switch videoRef.current->Nullable.toOption {
    | None => ()
    | Some(video) =>
      let currentTime = Video.currentTime(video)
      let duration = Video.duration(video)
      let duration = JsValue.isTruthy(duration) ? duration : 0.
      onSeek(Numbers.clamp(currentTime + 5., 0., duration))
    }
  }, (onSeek, videoRef))
  let (showCursor, setShowCursor) = Bindings.ReactState.useBoolState(true)
  let cursorTimeoutRef = React.useRef(None)
  let onPointerMoveEmptySpace = React.useCallback1(() => {
    setShowCursor(true)
    if JsValue.isTruthy(cursorTimeoutRef.current) {
      Timer.clearOptionalTimeout(cursorTimeoutRef.current)
    }
    cursorTimeoutRef.current = Some(
      Timer.setTimeout(
        () => {
          setShowCursor(false)
          onEndHover()
        },
        2000.,
      ),
    )
  }, [onEndHover])
  let onPointerLeaveEmptySpace = React.useCallback0(() => {
    setShowCursor(false)
    if JsValue.isTruthy(cursorTimeoutRef.current) {
      Timer.clearOptionalTimeout(cursorTimeoutRef.current)
    }
  })
  // On touch, the first tap shows controls without activating anything.
  let timeoutRef = React.useRef(None)
  let onPointerDown = React.useCallback1(event => {
    if ReactEvent.Pointer.pointerType(event) !== "mouse" && !hovered {
      ReactEvent.Pointer.preventDefault(event)
    }
    Timer.clearOptionalTimeout(timeoutRef.current)
  }, [hovered])
  let onHoverWithTimeout = React.useCallback1((_event: ReactEvent.Pointer.t) => {
    onHover()
    Timer.clearOptionalTimeout(timeoutRef.current)
  }, [onHover])
  let onEndHoverWithTimeout = React.useCallback1(event => {
    if ReactEvent.Pointer.pointerType(event) !== "mouse" {
      Timer.setTimeout(onEndHover, 3000.)->ignore
    } else {
      onEndHover()
    }
  }, [onEndHover])
  let showControls =
    ((focused || autoplayDisabled) && !playing) || (interactingViaKeypress ? hasFocus : hovered)
  // Subtitle cues grow upwards when controls are visible.
  React.useEffect2(() => {
    updateCuePositions(Some(showControls))
    None
  }, (showControls, updateCuePositions))
  if isGif {
    <GifPresentationControls
      isPlaying=playing isLoading=showSpinner onPress=onPressPlayPause altText=?props.altText
    />
  } else {
    <div
      style={ReactDOM.Style.unsafeAddStyle(
        {},
        {
          "position": "absolute",
          "inset": 0,
          "overflow": "hidden",
          "display": "flex",
          "flexDirection": "column",
        },
      )}
      onClick={event => {
        ReactEvent.Mouse.stopPropagation(event)
        setInteractingViaKeypress(false)
      }}
      onPointerEnter=onHoverWithTimeout
      onPointerMove=onHoverWithTimeout
      onPointerLeave=onEndHoverWithTimeout
      onPointerDown
      onFocus={_ => onFocus()}
      onBlur={_ => onBlur()}
      onKeyDown
    >
      <Bindings.NativePressable
        accessibilityRole=#button
        onPointerEnter=onPointerMoveEmptySpace
        onPointerMove=onPointerMoveEmptySpace
        onPointerLeave=onPointerLeaveEmptySpace
        accessibilityLabel={!focused
          ? l(Lingui.msg({message: "Unmute video"}))
          : playing
          ? l(Lingui.msg({message: "Pause video"}))
          : l(Lingui.msg({message: "Play video"}))}
        accessibilityHint=""
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.web(
            Style.Object(
              dict{"cursor": JsValue.toUnknown(showCursor || !playing ? "pointer" : "none")},
            ),
          ),
        ])}
        onPress=onPressEmptySpace
      />
      {!showControls && !focused && duration > 0.
        ? <TimeIndicator time={Math.floor(duration - currentTime)} />
        : Bindings.ReactElements.falseNode}
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flexShrink0,
          RescriptUi.wFull,
          RescriptUi.pxXs,
          RescriptUi.web(
            Style.Object(
              dict{
                "background": JsValue.toUnknown(
                  "linear-gradient(rgba(0, 0, 0, 0), rgba(0, 0, 0, 0.4), rgba(0, 0, 0, 0.7))",
                ),
              },
            ),
          ),
          Style.Object(dict{"opacity": JsValue.toUnknown(showControls ? 1 : 0)}),
          Style.Object(dict{"transition": JsValue.toUnknown("opacity 0.2s ease-in-out")}),
        ])}
      >
        {!volumeHovered || isTouchDevice
          ? <Scrubber
              duration
              currentTime
              onSeek
              onSeekStart
              onSeekEnd
              seekLeft
              seekRight
              togglePlayPause
              drawFocus
            />
          : Bindings.ReactElements.falseNode}
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.pxXs,
            RescriptUi.pbSm,
            RescriptUi.gapSm,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
          ])}
        >
          <ControlButton
            active=playing
            activeLabel={l(Lingui.msg({message: "Pause"}))}
            inactiveLabel={l(Lingui.msg({message: "Play"}))}
            activeIcon=SvgIconPause.\"Pause_Filled_Corner0_Rounded"
            inactiveIcon=SvgIconPlay.\"Play_Filled_Corner0_Rounded"
            onPress=onPressPlayPause
          />
          <Bindings.NativeView style=RescriptUi.flex1 />
          {Math.round(duration) > 0.
            ? <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.pxXs,
                  Style.Object(
                    dict{
                      "color": JsValue.toUnknown(t.palette->RescriptUi.white),
                      "fontVariant": JsValue.toUnknown(["tabular-nums"]),
                    },
                  ),
                ])}
              >
                {React.string(FormatTime.formatTime(currentTime))}
                {React.string(" / ")}
                {React.string(FormatTime.formatTime(duration))}
              </RescriptUi.Text>
            : Bindings.ReactElements.falseNode}
          {hasSubtitleTrack
            ? <ControlButton
                active=subtitlesEnabled
                activeLabel={l(Lingui.msg({message: "Disable captions"}))}
                inactiveLabel={l(Lingui.msg({message: "Enable captions"}))}
                activeIcon=SvgIconCC.\"CC_Filled_Corner0_Rounded"
                inactiveIcon=SvgIconCC.\"CC_Stroke2_Corner0_Rounded"
                onPress=onPressSubtitles
              />
            : Bindings.ReactElements.falseNode}
          <VolumeControl
            muted
            changeMuted
            hovered=volumeHovered
            onHover=onVolumeHover
            onEndHover=onVolumeEndHover
            drawFocus
          />
          {!isMobileIos
            ? <ControlButton
                active=isFullscreen
                activeLabel={l(Lingui.msg({message: "Exit fullscreen"}))}
                inactiveLabel={l(Lingui.msg({message: "Enter fullscreen"}))}
                activeIcon=SvgIconArrowsDiagonal.\"ArrowsDiagonalIn_Stroke2_Corner0_Rounded"
                inactiveIcon=SvgIconArrowsDiagonal.\"ArrowsDiagonalOut_Stroke2_Corner0_Rounded"
                onPress=onPressFullscreen
              />
            : Bindings.ReactElements.falseNode}
        </Bindings.NativeView>
      </Bindings.NativeView>
      {showSpinner || error
        ? <Bindings.NativeView
            pointerEvents=#none
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.inset0,
              RescriptUi.justifyCenter,
              RescriptUi.alignCenter,
            ])}
          >
            {showSpinner
              ? <VideoEmbedUi.Loader fill={t.palette->RescriptUi.white} size=#lg />
              : Bindings.ReactElements.falseNode}
            {error
              ? <RescriptUi.Text
                  style={Style.Object(
                    dict{"color": JsValue.toUnknown(t.palette->RescriptUi.white)},
                  )}
                >
                  {Lingui.trans(Lingui.msg({message: "An error occurred"}))}
                </RescriptUi.Text>
              : Bindings.ReactElements.falseNode}
          </Bindings.NativeView>
        : Bindings.ReactElements.falseNode}
    </div>
  }
})

let make = \"Controls"
