module Style = NativeStyle
@module("#/env") external isAndroid: bool = "IS_ANDROID"
type props = {altText: option<string>, isAltExpanded: bool, onToggleAltExpanded: unit => unit}
type styles = {altWrap: Style.t}

let styles: styles = NativeApi.StyleSheet.create({
  altWrap: Style.Object(
    dict{"borderRadius": JsValue.toUnknown(12), "overflow": JsValue.toUnknown("hidden")},
  ),
})

let \"Footer" = React.component(({altText, isAltExpanded, onToggleAltExpanded}: props) => {
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  let insets = NativeSafeArea.useInsets()
  let sideInset = Math.max(insets.left, insets.right)
  let screenHeight = NativeSafeArea.useFrame().height
  let isMomentumScrolling = React.useRef(false)
  switch altText {
  | Some(altText) if JsValue.isTruthy(altText) =>
    let maxHeight = screenHeight / 2.
    <NativeView.Styled
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.left0,
        RescriptUi.right0,
        RescriptUi.bottom0,
        RescriptUi.pointerEventsBoxNone,
        Style.Object(
          dict{
            "paddingBottom": JsValue.toUnknown(insets.bottom + 8.),
            "paddingHorizontal": JsValue.toUnknown(sideInset),
          },
        ),
      ])}
    >
      <NativeView.Styled style={Style.Array([RescriptUi.mxMd, styles.altWrap])}>
        <ExpoBlur.Content
          intensity=16.
          tint=#dark
          style={Style.Array([
            RescriptUi.mobileStyle({
              ios: Style.Object(dict{"backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.5)")}),
              android: Style.Object(
                dict{"backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.7)")},
              ),
            }),
          ])}
        >
          <NativeView.MomentumScroll
            style={Style.Object(dict{"maxHeight": JsValue.toUnknown(maxHeight)})}
            scrollEnabled=isAltExpanded
            onMomentumScrollBegin={() => isMomentumScrolling.current = true}
            onMomentumScrollEnd={() => isMomentumScrolling.current = false}
            contentContainerStyle={Style.Array([RescriptUi.pxMd, RescriptUi.pySm])}
          >
            <NativeView.AccessibleButton
              accessibilityRole=#button
              accessibilityLabel={l(Lingui.msg({message: "Expand alt text"}))}
              accessibilityHint=""
            >
              {
                /* Keep tap handlers on the selectable native Text itself: a parent touchable consumes the long press. */
              }
              <RescriptUi.SelectableText
                emoji=true
                selectable=true
                style={Style.Array([
                  RescriptUi.textSm,
                  Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.white(t.palette))}),
                ])}
                numberOfLines={isAltExpanded ? None : Some(3)}
                onPress={() => {
                  if !isMomentumScrolling.current {
                    NativeApi.LayoutAnimation.configureNextSpring({
                      duration: 450.,
                      update: {kind: #spring, springDamping: 1.},
                    })
                    onToggleAltExpanded()
                  }
                }}
                // Android consumes a held tap unless we provide an empty handler; iOS
                // must leave it unset so native long-press selection is not cancelled.
                onLongPress={isAndroid ? Some(() => ()) : None}
              >
                {React.string(altText)}
              </RescriptUi.SelectableText>
            </NativeView.AccessibleButton>
          </NativeView.MomentumScroll>
        </ExpoBlur.Content>
      </NativeView.Styled>
    </NativeView.Styled>
  | _ => React.null
  }
})

let make = \"Footer"
