module Style = NativeStyle
module Post = RescriptAtproto.PostView
module Video = RescriptAtproto.VideoView

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

// A pooled player can be started by the user rather than by activation.
let userStartedPlayers: WeakSet.t<ExpoVideo.player> = WeakSet.make()
let markUserStartedPlayback = player => userStartedPlayers->WeakSet.add(player)->ignore
let consumeUserStartedPlayback = player => userStartedPlayers->WeakSet.delete(player)

let presentation = VideoEmbedShared.presentation

let isTallAspectRatio = (ratio: Nullable.t<Video.aspectRatio>) =>
  switch ratio {
  | Nullable.Value(ratio) =>
    let width = Video.aspectWidth(ratio)->Option.getOr(1.)
    let height = Video.aspectHeight(ratio)->Option.getOr(1.)
    width / height <= 9. / 16.
  | _ => false
  }

let usePlaybackTelemetry = (
  player,
  active,
  playlist,
  presentation: PlaybackTelemetry.presentation,
) => {
  let analytics = PostUi.useAnalytics()
  let telemetryRef = React.useRef(None)
  React.useEffect3(() => {
    if !active {
      None
    } else {
      let telemetry = switch telemetryRef.current {
      | Some(telemetry) => telemetry
      | None =>
        let telemetry = PlaybackTelemetry.createPlaybackTelemetry({
          surface: #immersiveFeed,
          presentation,
        })
        telemetryRef.current = Some(telemetry)
        telemetry
      }
      let preloaded = ExpoVideo.status(player) === #readyToPlay
      telemetry.activated(Nullable.make(({preloaded: preloaded}: PlaybackTelemetry.activation)))
      if preloaded {
        telemetry.ready()
      }
      Some(() => telemetry.deactivated())
    }
  }, (active, player, presentation))
  ExpoVideo.useStatusChange(player, event => {
    switch event.status {
    | #readyToPlay => telemetryRef.current->Option.forEach(telemetry => telemetry.ready())
    | #error =>
      let message =
        event.error
        ->Nullable.toOption
        ->Option.flatMap(error => Nullable.toOption(error.message))
        ->Option.getOr("unknown")
      telemetryRef.current->Option.forEach(telemetry => telemetry.error(JsValue.toUnknown(message)))
      if active {
        VideoEmbedShared.failureMetric(
          analytics,
          {
            surface: #immersiveFeed,
            presentation,
            errorClass: "PlayerError",
            errorMessage: message->String.slice(~start=0, ~end=256),
            playlist,
          },
        )
      }
    | _ => ()
    }
  })
  ExpoVideo.usePlayingChange(player, event => {
    if event.isPlaying {
      telemetryRef.current->Option.forEach(telemetry => telemetry.playing())
    }
  })
}

type itemProps = {player: ExpoVideo.player, embed: Video.t, post: Post.t, active: bool}

module Item = {
  @react.componentWithProps
  let make = ({player, embed, post, active}: itemProps) => {
    let {bottom} = NativeSafeArea.useInsets()
    let (isReady, setIsReady) = ReactState.useBoolState(!AppEnv.isAndroid)
    let reportDialogMetadata = ReportDialogMetadataContext.useReportDialogMetadataContext()
    let analytics = PostUi.useAnalytics()
    let playbackStartTracked = React.useRef(false)
    let videoWatchBinding = FeedFeedback.useVideoWatchBinding()
    let videoDurationSeconds = React.useRef(None)
    let (durationTracker, _) = React.useState(() => {
      let tracker = VideoFeedFeedback.createBoundPlaybackDurationTracker({
        enabled: !VideoEmbedShared.isGif(embed),
        binding: videoWatchBinding,
        mode: {muted: ExpoVideo.muted(player), fullscreen: false, autoplay: true},
        onSegment: (segment, binding, mode) => {
          VideoEmbedShared.durationMetric(
            analytics,
            {
              playbackSessionId: segment.playbackSessionId,
              segmentIndex: segment.segmentIndex,
              durationMs: segment.durationMs,
              endReason: segment.endReason,
              loop: segment.loop,
              postUri: Some(Post.uri(post)),
              postAuthorDid: Some(Post.authorDid(post)),
              context: #immersiveFeed,
              presentation: presentation(embed),
            },
          )
          VideoFeedFeedback.sendVideoWatchSegment({
            binding,
            segment,
            mode,
            context: #immersiveFeed,
            videoDurationSeconds: ?videoDurationSeconds.current,
          })
        },
      })
      tracker.setForeground(AppState.getCurrentState() === Nullable.make(#active))
      tracker
    })
    AppState.useOnAppStateChange(state => durationTracker.setForeground(state === #active))
    React.useEffect2(() => {
      durationTracker.setActive(active)
      None
    }, (active, durationTracker))
    React.useEffect2(() => {
      durationTracker.rebind(videoWatchBinding)
      None
    }, (durationTracker, videoWatchBinding))
    React.useEffect1(() => Some(() => durationTracker.flush(#unmounted)), [durationTracker])
    usePlaybackTelemetry(player, active, Video.playlist(embed), presentation(embed))
    ExpoVideo.useTimeUpdate(player, event => {
      durationTracker.observeProgress(event.currentTime)
      if AppEnv.isAndroid && !isReady && event.currentTime >= 0.05 {
        setIsReady(true)
      }

      // A pooled player may already have a different source. Record timestamps
      // only for the item presently active on screen.
      if (
        active &&
        !VideoEmbedShared.isGif(embed) &&
        JsValue.isFiniteNumber(event.currentTime) &&
        event.currentTime >= 0.
      ) {
        switch reportDialogMetadata {
        | Null.Value(metadata) => metadata.current.videoTimestampSeconds = Some(event.currentTime)
        | Null.Null => ()
        }
      }
      if (
        active &&
        !playbackStartTracked.current &&
        VideoAnalytics.hasPlaybackStarted(event.currentTime)
      ) {
        playbackStartTracked.current = true
        VideoEmbedShared.startMetric(
          analytics,
          {
            postUri: Some(Post.uri(post)),
            postAuthorDid: Some(Post.authorDid(post)),
            context: #immersiveFeed,
            presentation: presentation(embed),
            autoplay: true,
          },
        )
      }
    })
    ExpoVideo.usePlayingChange(player, event => {
      if event.isPlaying {
        durationTracker.setMode({autoplay: !consumeUserStartedPlayback(player)})
      }
      durationTracker.setPlaying(event.isPlaying)
    })
    ExpoVideo.useMutedChange(player, event => durationTracker.setMode({muted: event.muted}))
    ExpoVideo.useSourceLoad(player, event => {
      // Ignore the duration of another item's preloaded source.
      switch VideoFeedFeedback.getSourceLoadDurationSeconds(event, Video.playlist(embed)) {
      | Some(seconds) => videoDurationSeconds.current = Some(seconds)
      | None => ()
      }
    })
    ExpoVideo.useStatusChange(player, event => {
      if event.status === #error {
        durationTracker.flush(#error)
      }
    })
    <ExpoVideo.View
      accessible=false
      style={Style.Array([
        RescriptUi.absolute,
        Style.Object(
          dict{
            "top": JsValue.toUnknown(0),
            "left": JsValue.toUnknown(0),
            "right": JsValue.toUnknown(0),
            "bottom": JsValue.toUnknown(bottom + VideoFeedScrubber.\"VIDEO_PLAYER_BOTTOM_INSET"),
          },
        ),
        isReady ? Style.False : Style.Object(dict{"opacity": JsValue.toUnknown(0)}),
      ])}
      player
      nativeControls=false
      contentFit={isTallAspectRatio(Video.aspectRatioOrAbsent(embed)->Nullable.fromOption)
        ? #cover
        : #contain}
      accessibilityIgnoresInvertColors=true
    />
  }
}

module TapArea = {
  module Button = {
    type props = {
      disabled: bool,
      @as("aria-valuetext") ariaValueText: string,
      label: string,
      accessibilityHint: string,
      onPress: unit => unit,
      style: Style.t,
      children: React.element,
    }

    @module("#/components/Button") external make: React.component<props> = "Button"
  }

  type logDetails = {safeMessage: JsPromise.reason}

  @module("#/logger") @scope("logger")
  external logError: (string, logDetails) => unit = "error"

  @react.component
  let make = (~player: ExpoVideo.player, ~post: Post.t) => {
    let {translate} = Lingui.useLingui()
    let doubleTap = React.useRef(Null.null)
    let haptics = ProfileHeaderActionsUi.useHaptics()
    let (queueLike, _) = PostMutations.usePostLikeMutationQueue(post, None, None, #ImmersiveVideo)
    let feedItem = FeedFeedback.useFeedItemFeedback()
    let {isPlaying} = ExpoVideo.usePlayingEvent(player, {isPlaying: ExpoVideo.playing(player)})
    let isMounted = React.useRef(false)
    React.useEffect0(() => {
      isMounted.current = true
      Some(() => isMounted.current = false)
    })
    let togglePlayPause = useNonReactiveCallback(() => {
      if isMounted.current {
        doubleTap.current = Null.null
        NativeControl.tryCatchSync(
          () => {
            if ExpoVideo.playing(player) {
              ExpoVideo.pause(player)
            } else {
              markUserStartedPlayback(player)
              ExpoVideo.play(player)
            }
          },
          error => logError("Could not toggle play/pause", {safeMessage: error}),
        )
      }
    })
    let onPress = () => {
      switch doubleTap.current {
      | Null.Value(timer) if JsValue.isTruthy(timer) =>
        Timer.clearTimeout(timer)
        doubleTap.current = Null.null
        haptics.tap()
        queueLike()->ignore
        feedItem.send(Nullable.make("app.bsky.feed.defs#interactionLike"))->ignore
      | _ => doubleTap.current = Null.make(Timer.setTimeout(togglePlayPause, 200.))
      }
    }
    <Button
      disabled=false
      ariaValueText={isPlaying
        ? translate(Lingui.msgTag`Video is playing`)
        : translate(Lingui.msgTag`Video is paused`)}
      label={translate(
        Lingui.msgTag`Video from ${Lingui.Text(
          Handles.sanitizeHandle(
            ProfileModeration.handle(PostModeration.author(post)),
            Some("@"),
            None,
          ),
        )}. Tap to play or pause the video`,
      )}
      accessibilityHint={translate(Lingui.msgTag`Double tap to like`)}
      onPress
      style={Style.Array([RescriptUi.absolute, RescriptUi.inset0, RescriptUi.z10])}
    >
      <NativeView />
    </Button>
  }
}

let \"VideoItemInner" = Item.make
let \"PlayPauseTapArea" = TapArea.make
