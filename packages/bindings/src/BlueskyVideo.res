// The installed @bsky.app/video native class and native-event payloads. Keep
// its real ref identity and event objects; no app-specific playback policy.
type t
type event<'a> = {nativeEvent: 'a}
type active = {isActive: bool}
type loading = {isLoading: bool}
type muted = {isMuted: bool}
type fullscreen = {isFullscreen: bool}
type status = [#playing | #paused]
type statusEvent = {status: status}
type timeEvent = {timeRemaining: float, duration: option<float>}

type errorEvent = {
  error: string,
  errorDescription?: string,
  errorDomain?: string,
  errorCode?: float,
  errorCodeName?: string,
  httpResponseCode?: float,
  underlyingErrorDomain?: string,
  underlyingErrorCode?: float,
}

type props = {
  url: string,
  autoplay: bool,
  beginMuted?: bool,
  forceTakeover?: bool,
  accessibilityHint?: string,
  accessibilityLabel?: string,
  onActiveChange?: event<active> => unit,
  onLoadingChange?: event<loading> => unit,
  onMutedChange?: event<muted> => unit,
  onPlayerPress?: unit => unit,
  onStatusChange?: event<statusEvent> => unit,
  onTimeRemainingChange?: event<timeEvent> => unit,
  onFullscreenChange?: event<fullscreen> => unit,
  onError?: event<errorEvent> => unit,
  style?: NativeStyle.t,
  ref: React.ref<Null.t<t>>,
}

@module("@bsky.app/video") external make: React.component<props> = "BlueskyVideoView"
@send external togglePlayback: t => unit = "togglePlayback"
@send external toggleMuted: t => unit = "toggleMuted"
@send external enterFullscreen: (t, bool) => unit = "enterFullscreen"

// Keep the actual first-class callable for Worklets/main-thread scheduling.
type updateVideoFn = unit => promise<unit>

@module("@bsky.app/video")
external updateActiveVideoViewAsync: updateVideoFn = "updateActiveVideoViewAsync"

@module("@bsky.app/expo-bluesky-swiss-army/src/VisibilityView")
external updateActiveViewAsync: unit => promise<unit> = "updateActiveViewAsync"
