module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module GifView = Bindings.ExpoBlueskyGifView

@get @return(nullable)
external dimensions: EmbedPlayer.params => option<EmbedPlayer.dimensions> = "dimensions"

type props = {
  params: EmbedPlayer.params,
  thumb: option<string>,
  altText: string,
  isPreferredAltText: bool,
  hideAlt?: bool,
  minMobileAspectRatio?: float,
}

let \"GifEmbed" = React.component((props: props) => {
  let {params, thumb, altText, isPreferredAltText, ?hideAlt, ?minMobileAspectRatio} = props
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let autoplayDisabled = VideoEmbedUi.useAutoplayDisabled()
  let playerRef = React.useRef(Nullable.null)
  let (playerState, setPlayerState) = GifView.usePlayerState({
    isPlaying: !autoplayDisabled,
    isLoaded: false,
  })
  let onPlayerStateChange = (event: GifView.stateChangeEvent) => setPlayerState(event.nativeEvent)
  let onPress = () =>
    playerRef.current
    ->Nullable.toOption
    ->Option.forEach(player => GifView.toggleAsync(player)->ignore)
  let aspectRatio = switch dimensions(params) {
  | Some(dims) =>
    let ratio = dims.width / dims.height
    Float.isNaN(ratio) ? 1.0 : ratio
  | None => 1.0
  }
  let constrained = Math.max(aspectRatio, 0.5)
  <AutoSizedImage.Constrained
    aspectRatio=constrained minMobileAspectRatio={minMobileAspectRatio->Option.getOr(14.0 / 9.0)}
  >
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.roundedMd,
        RescriptUi.overflowHidden,
        Style.Object(
          dict{"backgroundColor": Bindings.JsValue.toUnknown(t.palette->RescriptUi.black)},
        ),
      ])}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}>
        <MediaInsetBorder />
        <GifPresentationControls
          onPress
          isPlaying=playerState.isPlaying
          isLoading={!playerState.isLoaded}
          altText=?{!(hideAlt->Option.getOr(false)) && isPreferredAltText ? Some(altText) : None}
        />
        <GifView
          source=params.playerUri
          sources=params.playerSources
          placeholderSource=thumb
          style={Style.Array([RescriptUi.flex1])}
          autoplay={!autoplayDisabled}
          onPlayerStateChange
          ref=playerRef
          accessibilityHint={l(Lingui.msgTag`Animated GIF`)}
          accessibilityLabel=altText
        />
        {!playerState.isPlaying
          ? <Fill
              style={Style.Array([
                Style.Object(
                  RescriptUi.themeName(t) == "light"
                    ? t.atoms->RescriptUi.bgContrast975
                    : t.atoms.bg,
                ),
                Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.3)}),
              ])}
            />
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
    </Bindings.NativeView>
  </AutoSizedImage.Constrained>
})

let make = \"GifEmbed"
