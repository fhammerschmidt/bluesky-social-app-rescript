module Animated = Bindings.Reanimated
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@module("#/env") external isNative: bool = "IS_NATIVE"

type props = {link: PostEmbedUi.link, params: EmbedPlayer.params, post?: RescriptAtproto.PostView.t}
@get @return(nullable) external postValue: props => option<RescriptAtproto.PostView.t> = "post"
// The aspect is already a native style record, not an array or registered ID.
external aspectStyle: EmbedPlayer.aspect => Style.t = "%identity"

type activation = {
  postUri: option<string>,
  postAuthorDid: option<string>,
  source: EmbedPlayer.source,
  playerType: EmbedPlayer.playerType,
  mediaType: [#video | #audio | #gif | #other],
}

@send
external playerActivated: (
  PostUi.analytics,
  @as("externalEmbed:playerActivated") _,
  activation,
) => unit = "metric"

module EventStopper = {
  type props = {style: Style.t, children: React.element}
  @module("#/view/com/util/EventStopper") external make: React.component<props> = "EventStopper"
}

let zLayer = zIndex => Style.Object(dict{"zIndex": Bindings.JsValue.toUnknown(zIndex)})

module PlaceholderOverlay = {
  type props = {
    isLoading: bool,
    isPlayerActive: bool,
    onPress: Bindings.NativeEvents.gestureResponderEvent => unit,
  }

  let make = React.component(({isLoading, isPlayerActive, onPress}: props) => {
    let l = Lingui.useLingui().translate
    if isPlayerActive && !isLoading {
      React.null
    } else {
      <Bindings.NativeView style={Style.Array([RescriptUi.absolute, RescriptUi.inset0, zLayer(2)])}>
        <Bindings.NativePressable.GestureButton
          accessibilityRole=#button
          accessibilityLabel={l(Lingui.msgTag`Play Video`)}
          accessibilityHint={l(Lingui.msgTag`Plays the video`)}
          onPress
          style={Style.Array([RescriptUi.flex1, RescriptUi.justifyCenter, RescriptUi.alignCenter])}
        >
          {!isPlayerActive
            ? <PlayButtonIcon />
            : <Bindings.NativeControls.BareActivityIndicator size=#large color="white" />}
        </Bindings.NativePressable.GestureButton>
      </Bindings.NativeView>
    }
  })
}

module Player = {
  type props = {isPlayerActive: bool, params: EmbedPlayer.params, onLoad: unit => unit}

  let make = React.component(({isPlayerActive, params, onLoad}: props) => {
    // Preserve the existing WebView navigation policy exactly.
    let onShouldStartLoadWithRequest = React.useCallback2(
      (event: Bindings.NativeWebView.request) =>
        event.url == params.playerUri ||
          ((params.source :> string)->String.startsWith("youtube") &&
            event.url->String.includes("www.youtube.com")),
      (params.playerUri, params.source),
    )
    if isPlayerActive {
      <>
        <EventStopper style={Style.Array([RescriptUi.absolute, RescriptUi.inset0, zLayer(3)])}>
          <Bindings.NativeWebView
            javaScriptEnabled=true
            onShouldStartLoadWithRequest
            mediaPlaybackRequiresUserAction=false
            allowsInlineMediaPlayback=true
            bounces=false
            allowsFullscreenVideo=true
            nestedScrollEnabled=true
            source={{uri: params.playerUri}}
            onLoad
            style=RescriptUi.bgTransparent
            setSupportMultipleWindows=false
          />
        </EventStopper>
        <KeepAwake />
      </>
    } else {
      React.null
    }
  })
}

let \"ExternalPlayer" = React.component((props: props) => {
  let {link, params} = props
  let post = props->postValue
  let t = RescriptUi.useTheme()
  let navigation = Bindings.ReactNavigation.useNavigation()
  let insets = Bindings.NativeSafeArea.useInsets()
  let windowDims = Bindings.NativeDimensions.useWindowDimensions()
  let externalEmbedsPrefs = ExternalMediaPrefs.useExternalEmbedsPrefs()
  let consentDialogControl = BadgeUi.useDialogControl()
  let ax = PostUi.useAnalytics()
  let (isPlayerActive, setIsPlayerActive) = Bindings.ReactState.useBoolState(false)
  let (isLoading, setIsLoading) = Bindings.ReactState.useBoolState(true)
  let activatePlayer = React.useCallback6(() => {
    if !isPlayerActive {
      playerActivated(
        ax,
        {
          postUri: post->Option.map(RescriptAtproto.PostView.uri),
          postAuthorDid: post->Option.map(RescriptAtproto.PostView.authorDid),
          source: params.source,
          playerType: params.type_,
          mediaType: EmbedPlayer.getEmbedPlayerMediaType(params.type_),
        },
      )
    }
    setIsPlayerActive(true)
  }, (
    ax,
    isPlayerActive,
    params.source,
    params.type_,
    post->Option.map(RescriptAtproto.PostView.authorDid),
    post->Option.map(RescriptAtproto.PostView.uri),
  ))
  let aspect = React.useMemo4(() =>
    EmbedPlayer.getPlayerAspect({
      type_: params.type_,
      width: windowDims.width,
      hasThumb: Bindings.JsValue.isTruthy(link.thumb),
    })
  , (params.type_, windowDims.width, windowDims.height, link.thumb))
  let viewRef = Animated.useViewAnimatedRef()
  let measure = Animated.measureRefValue
  let native = isNative
  let frameCallback = Animated.useFrameCallback(@directive("'worklet'") () => {
    switch measure(viewRef) {
    | Null.Value(measurement) if Bindings.JsValue.isTruthy(measurement) =>
      let realWinHeight = native
        ? (windowDims.height > windowDims.width ? windowDims.height : windowDims.width)
        : windowDims.height
      let top = measurement.pageY
      let bot = measurement.pageY + measurement.height
      let isVisible = top <= realWinHeight - insets.bottom && bot >= insets.top
      if !isVisible {
        Animated.scheduleOnRNBool(setIsPlayerActive, false)
      }
    | _ => ()
    }
  }, false)
  React.useEffect3(() => {
    if isPlayerActive {
      let unsubscribe = Bindings.ReactNavigation.addLifecycleListener(
        navigation,
        #blur,
        () => setIsPlayerActive(false),
      )
      Animated.setFrameActive(frameCallback, true)
      Some(
        () => {
          unsubscribe()
          Animated.setFrameActive(frameCallback, false)
        },
      )
    } else {
      None
    }
  }, (navigation, isPlayerActive, frameCallback))
  let onLoad = React.useCallback0(() => setIsLoading(false))
  let onPlayPress = React.useCallback4(event => {
    Bindings.NativeEvents.preventGestureDefault(event)
    let pref =
      externalEmbedsPrefs
      ->Nullable.toOption
      ->Option.flatMap(prefs => ExternalMediaPrefs.get(prefs, params.source))
    if Option.isNone(pref) {
      BadgeUi.openDialog(consentDialogControl)
    } else {
      activatePlayer()
    }
  }, (externalEmbedsPrefs, consentDialogControl, params.source, activatePlayer))
  let onAcceptConsent = React.useCallback1(() => activatePlayer(), [activatePlayer])
  <>
    <EmbedConsent control=consentDialogControl source=params.source onAccept=onAcceptConsent />
    <Animated.StyledRefView
      ref=viewRef
      collapsable=false
      style={Style.Array([aspectStyle(aspect), RescriptUi.overflowHidden])}
    >
      {switch link.thumb {
      | Some(thumb) if Bindings.JsValue.isTruthy(thumb) && (!isPlayerActive || isLoading) =>
        <>
          <Bindings.ExpoImage.LazyThumbnail
            style={Style.Array([RescriptUi.flex1])}
            source={{uri: thumb}}
            accessibilityIgnoresInvertColors=true
            loading=#lazy
          />
          <Fill
            style={Style.Array([
              Style.Object(
                RescriptUi.themeName(t) == "light" ? t.atoms->RescriptUi.bgContrast975 : t.atoms.bg,
              ),
              Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.3)}),
            ])}
          />
        </>
      | _ =>
        <Fill
          style={Style.Array([
            Style.Object(
              dict{
                "backgroundColor": Bindings.JsValue.toUnknown(
                  RescriptUi.themeName(t) == "light" ? t.palette->RescriptUi.contrast975 : "black",
                ),
                "opacity": Bindings.JsValue.toUnknown(0.3),
              },
            ),
          ])}
        />
      }}
      <PlaceholderOverlay isLoading isPlayerActive onPress=onPlayPress />
      <Player isPlayerActive params onLoad />
    </Animated.StyledRefView>
  </>
})

let make = \"ExternalPlayer"
