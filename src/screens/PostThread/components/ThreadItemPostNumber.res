module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

// Map Android font scales to the inline badge's baseline offset.
let androidInlineOffsets = [
  (0.85, 2.0),
  (1.0, 4.0),
  (1.15, 6.0),
  (1.3, 8.0),
  (1.5, 10.0),
  (1.8, 12.0),
  (2.0, 14.0),
]

let \"POST_NUMBER_INLINE_OFFSET" = 14.0
let iosSystemFontDescent = 0.2412

let getAndroidInlineOffset = fontScale => {
  let (_, offset) =
    androidInlineOffsets->Array.reduce((0.85, 2.0), (
      (nearestScale, _) as nearest,
      (candidateScale, _) as candidate,
    ) =>
      Math.abs(candidateScale - fontScale) < Math.abs(nearestScale - fontScale)
        ? candidate
        : nearest
    )
  offset
}

type numbering = {opThreadPostIndex?: float, opThreadPostCount?: float}
type props = {value: Nullable.t<numbering>, inline?: bool}

let getNumbering = value =>
  switch value {
  | Nullable.Value({?opThreadPostIndex, ?opThreadPostCount}) => (
      opThreadPostIndex,
      opThreadPostCount,
    )
  | _ => (None, None)
  }

let useHasThreadItemPostNumber = value =>
  switch getNumbering(value) {
  | (Some(index), Some(count)) => index >= 1.0 && count >= 1.0 && index <= count
  | _ => false
  }

let \"ThreadItemPostNumber" = React.component(({value, ?inline}: props) => {
  let inline = inline->Option.getOr(true)
  let t = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let nativeFontScale = RescriptUi.useNativeFontScale()
  let shouldRender = useHasThreadItemPostNumber(value)
  switch getNumbering(value) {
  | (Some(index), Some(count)) if shouldRender =>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flexShrink0,
        RescriptUi.roundedFull,
        Style.Object(RescriptUi.bgContrast50(t.atoms)),
        !inline ? RescriptUi.selfStart : Style.False,
        RescriptUi.ios(RescriptUi.py2xs),
        Style.Object(
          dict{
            "paddingLeft": Bindings.JsValue.toUnknown(5),
            "paddingRight": Bindings.JsValue.toUnknown(5),
          },
        ),
        inline
          ? RescriptUi.allPlatformStyles({
              // Native inline views align their bottom to the text baseline.
              android: Style.Object(
                dict{
                  "transform": Bindings.JsValue.toUnknown([
                    {"translateY": getAndroidInlineOffset(nativeFontScale)},
                  ]),
                },
              ),
              ios: Style.Object(
                dict{
                  "transform": Bindings.JsValue.toUnknown([
                    {
                      "translateY": RescriptUi.atomPaddingBottom(RescriptUi.py2xs) +
                      RescriptUi.atomFontSize(RescriptUi.textXs) *
                      nativeFontScale *
                      iosSystemFontDescent,
                    },
                  ]),
                },
              ),
              // Keep the badge at its usual height even with emoji-only text.
              web: Style.Object(
                dict{
                  "lineHeight": Bindings.JsValue.toUnknown(
                    RescriptUi.atomFontSize(RescriptUi.textXs) *
                    RescriptUi.atomLineHeight(RescriptUi.leadingNormal),
                  ),
                },
              ),
            })
          : Style.Object(
              dict{
                "top": Bindings.JsValue.toUnknown(-2),
                "marginBottom": Bindings.JsValue.toUnknown(-2),
              },
            ),
      ])}
    >
      <Bindings.NativeControls.LabeledText
        accessibilityLabel={translate(
          Lingui.msg({
            message: Lingui.macroTemplate`Post ${Lingui.Number(index)} of ${Lingui.Number(count)}`,
            context: "post-number-in-thread",
            comment: "Screen reader label indicating post count in a thread, e.g., the 3rd post of 5 total is 'Post 3 of 5'",
          }),
        )}
        accessibilityHint=""
        style={Style.Array([
          RescriptUi.textXs,
          RescriptUi.fontMedium,
          Style.Object(t.atoms.text_contrast_medium),
          Style.Object(dict{"fontVariant": Bindings.JsValue.toUnknown(["tabular-nums"])}),
        ])}
      >
        {Lingui.trans(
          Lingui.msg({
            message: Lingui.macroTemplate`${Lingui.Number(index)}/${Lingui.Number(count)}`,
            context: "post-number-in-thread",
            comment: "Badge indicating post count in a thread, e.g., the 3rd post of 5 total is '3/5'",
          }),
        )}
      </Bindings.NativeControls.LabeledText>
    </Bindings.NativeView>
  | _ => React.null
  }
})

let make = \"ThreadItemPostNumber"
