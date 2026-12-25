module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui

type props = {onPress: unit => unit, isPlaying: bool, isLoading?: bool, altText?: string}

let \"GifPresentationControls" = React.component((props: props) => {
  let {onPress, isPlaying} = props
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  let largeBadge = VideoEmbedUi.useLargeAltBadgeEnabled()
  <>
    <VideoEmbedUi.OverlayButton
      label={isPlaying
        ? l(Lingui.msg({message: "Pause GIF"}))
        : l(Lingui.msg({message: "Play GIF"}))}
      accessibilityHint={l(Lingui.msg({message: "Plays or pauses the GIF"}))}
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.inset0,
        Style.Object(dict{"zIndex": JsValue.toUnknown(2)}),
      ])}
      onPress
    >
      {if props.isLoading->Option.getOr(false) {
        <Bindings.NativeView
          style={Style.Array([RescriptUi.alignCenter, RescriptUi.justifyCenter])}
        >
          <Bindings.NativeControls.BareActivityIndicator size=#large color="white" />
        </Bindings.NativeView>
      } else if !isPlaying {
        <PlayButtonIcon />
      } else {
        <></>
      }}
    </VideoEmbedUi.OverlayButton>
    {!isPlaying
      ? <Fill
          style={Style.Array([
            Style.Object(
              RescriptUi.themeName(t) === "light" ? t.atoms->RescriptUi.bgContrast975 : t.atoms.bg,
            ),
            Style.Object(dict{"opacity": JsValue.toUnknown(0.2), "zIndex": JsValue.toUnknown(1)}),
          ])}
        />
      : Bindings.ReactElements.falseNode}
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.flexRow,
        RescriptUi.z10,
        Style.Object(
          dict{
            "bottom": JsValue.toUnknown(RescriptUi.pXs->RescriptUi.padding),
            "right": JsValue.toUnknown(RescriptUi.pXs->RescriptUi.padding),
            "gap": JsValue.toUnknown(3),
          },
        ),
        largeBadge ? Style.Object(dict{"gap": JsValue.toUnknown(4)}) : Style.False,
      ])}
    >
      <Bindings.NativeView
        accessible=false
        style={Style.Array([
          RescriptUi.justifyCenter,
          RescriptUi.roundedSm,
          RescriptUi.pXs,
          RescriptUi.z10,
          Style.Object(t.atoms.bg_contrast_25),
          largeBadge ? Style.Object(dict{"padding": JsValue.toUnknown(6)}) : Style.False,
          Style.Object(dict{"opacity": JsValue.toUnknown(0.8)}),
        ])}
      >
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.fontBold,
            largeBadge ? RescriptUi.textXs : Style.Object(dict{"fontSize": JsValue.toUnknown(8)}),
          ])}
        >
          {Lingui.trans(Lingui.msg({message: "GIF"}))}
        </RescriptUi.Text>
      </Bindings.NativeView>
      {switch props.altText {
      | Some(altText) if JsValue.isTruthy(altText) => <VideoEmbedUi.AltBadge text=altText />
      | Some(altText) => React.string(altText)
      | None => Bindings.ReactElements.undefined
      }}
    </Bindings.NativeView>
  </>
})

let make = \"GifPresentationControls"
