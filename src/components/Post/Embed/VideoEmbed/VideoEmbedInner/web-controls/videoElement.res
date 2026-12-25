module Video = Bindings.BrowserVideo
module Timer = Bindings.Timer
module State = Bindings.ReactState

@module("#/env") external isWebSafari: bool = "IS_WEB_SAFARI"
type logDetails = {message: Bindings.JsPromise.reason}
@module("#/logger") @scope("logger") external warn: (string, logDetails) => unit = "warn"

type update = State.BoolUpdate.update

type result = {
  play: unit => unit,
  pause: unit => unit,
  togglePlayPause: unit => unit,
  duration: float,
  currentTime: float,
  playing: bool,
  muted: bool,
  changeMuted: update => unit,
  buffering: bool,
  error: bool,
  canPlay: bool,
}

let wasInterrupted = error =>
  error
  ->Bindings.JsPromise.rawMessageText
  ->Option.mapOr(false, message =>
    message->String.includes("The play() request was interrupted by a call to pause()")
  )

let userAgentBlocked = error =>
  error
  ->Bindings.JsPromise.rawMessageText
  ->Option.mapOr(false, message =>
    message->String.includes("The request is not allowed by the user agent")
  )

let round = value => {
  let rounded = Math.round(value * 100.) / 100.
  Bindings.JsValue.isTruthy(rounded) ? rounded : 0.
}

let useVideoElement = (videoRef: React.ref<Nullable.t<Video.element>>) => {
  let (playing, setPlaying) = State.useBoolState(false)
  let (muted, setMuted) = State.useBoolState(true)
  let (currentTime, setCurrentTime) = State.useFloatState(0.)
  let (volume, setVolume) = VideoVolumeContext.useVideoVolumeState()
  let (duration, setDuration) = State.useFloatState(0.)
  let (buffering, setBuffering) = State.useBoolState(false)
  let (error, setError) = State.useBoolState(false)
  let (canPlay, setCanPlay) = State.useBoolState(false)
  let playWhenReadyRef = React.useRef(false)

  React.useEffect2(() => {
    videoRef.current->Nullable.toOption->Option.forEach(video => video->Video.setVolume(volume))
    None
  }, (videoRef, volume))

  React.useEffect2(() =>
    switch videoRef.current->Nullable.toOption {
    | None => None
    | Some(video) =>
      let bufferingTimeout = ref(None)
      let clearBufferingTimeout = () => {
        if Bindings.JsValue.isTruthy(bufferingTimeout.contents) {
          Timer.clearOptionalTimeout(bufferingTimeout.contents)
        }
      }

      setCurrentTime(round(Video.currentTime(video)))
      setDuration(round(Video.duration(video)))
      setMuted(Video.muted(video))
      setPlaying(!Video.paused(video))
      setVolume(State.FloatUpdate.Set(Video.volume(video)))

      let handleTimeUpdate = () =>
        switch videoRef.current->Nullable.toOption {
        | None => ()
        | Some(video) =>
          setCurrentTime(round(Video.currentTime(video)))

          // Safari may fire stalled between segments while playback progresses.
          if isWebSafari {
            clearBufferingTimeout()
            setBuffering(false)
          }
        }
      let handleDurationChange = () =>
        videoRef.current
        ->Nullable.toOption
        ->Option.forEach(video => setDuration(round(Video.duration(video))))
      let handlePlay = () => setPlaying(true)
      let handlePause = () => setPlaying(false)
      let handleVolumeChange = () =>
        videoRef.current->Nullable.toOption->Option.forEach(video => setMuted(Video.muted(video)))
      let handleError = () => setError(true)

      let handleCanPlay = Bindings.NativeControl.createSelectedOptionalAwaitGuard(() => {
        clearBufferingTimeout()
        setBuffering(false)
        setCanPlay(true)
        switch videoRef.current->Nullable.toOption {
        | Some(video) if playWhenReadyRef.current =>
          Some({
            start: () => Video.play(video),
            onSuccess: () => playWhenReadyRef.current = false,
            onFailure: reason => {
              if !userAgentBlocked(reason) && !wasInterrupted(reason) {
                Bindings.NativeControl.raiseReason(reason)
              }
              playWhenReadyRef.current = false
            },
          })
        | _ => None
        }
      })

      let handleCanPlayThrough = () => {
        clearBufferingTimeout()
        setBuffering(false)
      }
      let handleWaiting = () => {
        clearBufferingTimeout()
        // Delay to avoid frequent changes to the buffering state.
        bufferingTimeout := Some(Timer.setTimeout(() => setBuffering(true), 500.))
      }
      let handlePlaying = () => {
        clearBufferingTimeout()
        setBuffering(false)
        setError(false)
      }
      let handleStalled = () => {
        clearBufferingTimeout()
        bufferingTimeout := Some(Timer.setTimeout(() => setBuffering(true), 500.))
      }
      let handleEnded = () => {
        setPlaying(false)
        setBuffering(false)
        setError(false)
      }
      let abortController = Bindings.Abort.make()
      let signal = Bindings.Abort.signal(abortController)
      video->Video.addListener(#timeupdate, handleTimeUpdate, {Video.signal: signal})
      video->Video.addListener(#durationchange, handleDurationChange, {Video.signal: signal})
      video->Video.addListener(#play, handlePlay, {Video.signal: signal})
      video->Video.addListener(#pause, handlePause, {Video.signal: signal})
      video->Video.addListener(#volumechange, handleVolumeChange, {Video.signal: signal})
      video->Video.addListener(#error, handleError, {Video.signal: signal})
      video->Video.addCanPlayListener(handleCanPlay, {Video.signal: signal})
      video->Video.addListener(#canplaythrough, handleCanPlayThrough, {Video.signal: signal})
      video->Video.addListener(#waiting, handleWaiting, {Video.signal: signal})
      video->Video.addListener(#playing, handlePlaying, {Video.signal: signal})
      video->Video.addListener(#stalled, handleStalled, {Video.signal: signal})
      video->Video.addListener(#ended, handleEnded, {Video.signal: signal})
      Some(
        () => {
          Bindings.Abort.abort(abortController)
          Timer.clearOptionalTimeout(bufferingTimeout.contents)
        },
      )
    }
  , (videoRef, setVolume))

  let play = React.useCallback1(() => {
    switch videoRef.current->Nullable.toOption {
    | None => ()
    | Some(video) =>
      if Video.ended(video) {
        Video.setCurrentTime(video, 0.)
      }
      if Video.readyState(video) < Video.haveFutureData {
        playWhenReadyRef.current = true
      } else {
        Video.play(video)->Option.forEach(promise => {
          promise
          ->Bindings.JsPromise.catchRaw(
            error => {
              // Ignore the common interruption caused by racing a pause call.
              if !wasInterrupted(error) {
                warn("Error playing video:", {message: error})
              }
            },
          )
          ->ignore
        })
      }
    }
  }, [videoRef])

  let pause = React.useCallback1(() => {
    switch videoRef.current->Nullable.toOption {
    | None => ()
    | Some(video) =>
      Video.pause(video)
      playWhenReadyRef.current = false
    }
  }, [videoRef])

  let togglePlayPause = React.useCallback3(() =>
    switch videoRef.current->Nullable.toOption {
    | None => ()
    | Some(video) => Video.paused(video) ? play() : pause()
    }
  , (videoRef, play, pause))

  let changeMuted = React.useCallback1(newMuted => {
    switch videoRef.current->Nullable.toOption {
    | None => ()
    | Some(video) =>
      let value = switch newMuted {
      | State.BoolUpdate.Modify(update) => update(Video.muted(video))
      | Set(value) => value
      }
      Video.setMuted(video, value)
    }
  }, [videoRef])
  {
    play,
    pause,
    togglePlayPause,
    duration,
    currentTime,
    playing,
    muted,
    changeMuted,
    buffering,
    error,
    canPlay,
  }
}
