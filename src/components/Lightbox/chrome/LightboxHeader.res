module Style = NativeStyle

type props = {
  onRequestClose: unit => unit,
  onPressShare: unit => unit,
  onPressSave: unit => unit,
  imageCount: float,
  activeIndex: float,
}

let \"Header" = React.component((
  {onRequestClose, onPressShare, onPressSave, imageCount, activeIndex}: props,
) => {
  let l = Lingui.useLingui().translate
  let insets = NativeSafeArea.useInsets()
  // Pad both sides equally so the pager dots remain centered.
  let sideInset = Math.max(insets.left, insets.right)
  <NativeView.Styled
    style={Style.Array([
      RescriptUi.absolute,
      RescriptUi.top0,
      RescriptUi.left0,
      RescriptUi.right0,
      RescriptUi.flexRow,
      RescriptUi.justifyBetween,
      RescriptUi.alignCenter,
      RescriptUi.pointerEventsBoxNone,
      Style.Object(
        dict{
          "paddingTop": JsValue.toUnknown(insets.top + 8.),
          "paddingHorizontal": JsValue.toUnknown(sideInset + RescriptUi.spaceMd),
        },
      ),
    ])}
  >
    <ImageMenu onPressShare onPressSave />
    <PagerDots count=imageCount activeIndex />
    <CircleChromeButton
      icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"
      label={l(Lingui.msg({message: "Close image"}))}
      onPress=onRequestClose
    />
  </NativeView.Styled>
})

let make = \"Header"
