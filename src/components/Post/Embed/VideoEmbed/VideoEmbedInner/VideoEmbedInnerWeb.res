module Video = Bindings.BrowserVideo
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui

// Keep the exact existing constructors available to the error boundary.
let \"HLSUnsupportedError" = VideoWebErrors.unsupportedConstructor
let \"VideoNotFoundError" = VideoWebErrors.notFoundConstructor
let \"HLSFatalError" = VideoWebErrors.fatalConstructor

type playbackState = [#playing | #paused | #buffering]

type props = {
  embed: RescriptAtproto.VideoView.t,
  active: bool,
  setActive: unit => unit,
  onScreen: bool,
  lastKnownTime: React.ref<option<float>>,
  onPlaybackStart: bool => unit,
  onPlaybackProgress: (float, float) => unit,
  onPlaybackModeChange: VideoFeedFeedback.partialMode => unit,
  onPlaybackStateChange: playbackState => unit,
  onPlaybackEnd: unit => unit,
}

let isMuted = video => Video.muted(video) || Video.volume(video) === 0.

let \"VideoEmbedInnerWeb" = React.component((
  {
    embed,
    active,
    setActive,
    onScreen,
    lastKnownTime,
    onPlaybackStart,
    onPlaybackProgress,
    onPlaybackModeChange,
    onPlaybackStateChange,
    onPlaybackEnd,
  }: props,
) => {
  let containerRef = React.useRef(Nullable.null)
  let videoRef = React.useRef(Nullable.null)
  let (focused, setFocused) = Bindings.ReactState.useBoolState(false)
  let (hasSubtitleTrack, setHasSubtitleTrack) = Bindings.ReactState.useBoolState(false)
  let (hlsLoading, setHlsLoading) = Bindings.ReactState.useBoolState(false)
  let figId = React.useId()
  let l = Lingui.useLingui().translate
  let (isFullscreen, _) = UseFullscreen.useFullscreen(Some(containerRef))
  let isGif = RescriptAtproto.VideoView.presentation(embed) === Some("gif")
  let reportDialogMetadata = ReportDialogMetadataContext.useReportDialogMetadataContext()
  let playbackStartTrackedRef = React.useRef(false)
  let (error, setError) = Bindings.ReactState.useNullStateValueSetter(Null.null)
  switch error {
  | Null.Value(error) => Bindings.NativeControl.raiseReason(error)
  | _ => ()
  }
  let {hlsRef, loop, updateCuePositions} = VideoHlsLifecycle.useHLS({
    playlist: RescriptAtproto.VideoView.playlist(embed),
    setHasSubtitleTrack,
    setError,
    videoRef,
    setHlsLoading,
  })
  React.useEffect2(() => {
    onPlaybackModeChange({fullscreen: isFullscreen})
    None
  }, (isFullscreen, onPlaybackModeChange))
  React.useEffect1(() => {
    if JsValue.isTruthy(lastKnownTime.current) {
      switch (lastKnownTime.current, videoRef.current->Nullable.toOption) {
      | (Some(time), Some(video)) => Video.setCurrentTime(video, time)
      | _ => ()
      }
    }
    None
  }, [lastKnownTime])
  let alt = RescriptAtproto.VideoView.alt(embed)
  <Bindings.NativeView
    style={Style.Array([RescriptUi.flex1, RescriptUi.roundedMd, RescriptUi.overflowHidden])}
    accessibilityLabel={l(Lingui.msg({message: "Embedded video player"}))}
    accessibilityHint=""
  >
    <div ref={ReactDOM.Ref.domRef(containerRef)} style={{height: "100%", width: "100%"}}>
      <figure
        style={ReactDOM.Style.unsafeAddStyle({}, {"margin": 0, "position": "absolute", "inset": 0})}
      >
        <video
          ref={Video.domRef(videoRef)}
          poster=?{RescriptAtproto.VideoView.thumbnail(embed)}
          style={{width: "100%", height: "100%", objectFit: "contain"}}
          playsInline=true
          preload="none"
          muted={isGif || !focused}
          ariaLabelledby=?{if JsValue.isTruthy(alt) {
            Some(figId)
          } else {
            None
          }}
          onTimeUpdate={event => {
            let video = Video.mediaTarget(event)
            let currentTime = Video.currentTime(video)
            lastKnownTime.current = Some(currentTime)
            onPlaybackProgress(currentTime, Video.duration(video))
            if !playbackStartTrackedRef.current && VideoAnalytics.hasPlaybackStarted(currentTime) {
              playbackStartTrackedRef.current = true
              onPlaybackStart(!focused)
            }
            if !isGif && JsValue.isFiniteNumber(currentTime) && currentTime >= 0. {
              reportDialogMetadata
              ->Null.toOption
              ->Option.forEach(metadata =>
                metadata.current.videoTimestampSeconds = Some(currentTime)
              )
            }
          }}
          onPlaying={event => {
            onPlaybackModeChange({
              autoplay: !focused,
              muted: isMuted(Video.mediaTarget(event)),
              fullscreen: isFullscreen,
            })
            onPlaybackStateChange(#playing)
          }}
          onVolumeChange={event => onPlaybackModeChange({muted: isMuted(Video.mediaTarget(event))})}
          onPause={_ => onPlaybackStateChange(#paused)}
          onWaiting={_ => onPlaybackStateChange(#buffering)}
          onCanPlay={_ => {
            switch videoRef.current->Nullable.toOption {
            | Some(video) if Video.paused(video) => ()
            | _ => onPlaybackStateChange(#playing)
            }
          }}
          onEnded={Video.mediaHandler(onPlaybackEnd)}
          loop
        />
        {switch alt {
        | Some(alt) if JsValue.isTruthy(alt) =>
          <figcaption id=figId style=RescriptUi.srOnlyCss>{React.string(alt)}</figcaption>
        | Some(alt) => React.string(alt)
        | None => Bindings.ReactElements.undefined
        }}
      </figure>
      {!isFullscreen && !isGif
        ? switch alt {
          | Some(alt) if JsValue.isTruthy(alt) =>
            <VideoEmbedUi.AltBadge text=alt position=#"top-right" />
          | Some(alt) => React.string(alt)
          | None => Bindings.ReactElements.undefined
          }
        : Bindings.ReactElements.falseNode}
      <VideoControls
        videoRef
        hlsRef
        active
        setActive
        focused
        setFocused
        hlsLoading
        onScreen
        fullscreenRef=containerRef
        hasSubtitleTrack
        isGif
        altText=?alt
        updateCuePositions
      />
    </div>
  </Bindings.NativeView>
})

let make = \"VideoEmbedInnerWeb"
