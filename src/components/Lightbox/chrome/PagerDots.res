module Style = NativeStyle
type props = {count: float, activeIndex: float}
@get external countValue: props => float = "count"
@get external activeIndexValue: props => float = "activeIndex"

type styles = {
  root: Style.t,
  inner: Style.t,
  activeDot: Style.t,
  inactiveDot: Style.t,
  active: Style.t,
  inactive: Style.t,
}

let styles: styles = NativeApi.StyleSheet.create({
  root: Style.Object(
    dict{"borderRadius": JsValue.toUnknown(999), "overflow": JsValue.toUnknown("hidden")},
  ),
  inner: Style.Object(
    dict{
      "flexDirection": JsValue.toUnknown("row"),
      "alignItems": JsValue.toUnknown("center"),
      "justifyContent": JsValue.toUnknown("center"),
      "gap": JsValue.toUnknown(5),
      "paddingHorizontal": JsValue.toUnknown(10),
      "paddingVertical": JsValue.toUnknown(6),
      "backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.5)"),
    },
  ),
  activeDot: Style.Object(
    dict{
      "width": JsValue.toUnknown(6),
      "height": JsValue.toUnknown(6),
      "borderRadius": JsValue.toUnknown(3),
    },
  ),
  inactiveDot: Style.Object(
    dict{
      "width": JsValue.toUnknown(4),
      "height": JsValue.toUnknown(4),
      "borderRadius": JsValue.toUnknown(2),
    },
  ),
  active: Style.Object(dict{"backgroundColor": JsValue.toUnknown("#fff")}),
  inactive: Style.Object(dict{"backgroundColor": JsValue.toUnknown("rgba(255, 255, 255, 0.4)")}),
})

let \"PagerDots" = React.component(@directive("'use memo'") (props: props) => {
  let count = countValue(props)
  let activeIndex = activeIndexValue(props)
  if count <= 1. {
    React.null
  } else {
    let dots =
      JsArray.fromLength({length: count})
      ->JsArray.mapWithIndex((_, index) => {
        let isActive = Int.toFloat(index) === activeIndex
        <NativeView
          key={Int.toString(index)}
          style={Style.Array([
            isActive ? styles.active : styles.inactive,
            isActive ? styles.activeDot : styles.inactiveDot,
          ])}
        />
      })
      ->React.array
    <NativeView.Styled style=styles.root>
      <ExpoBlur.Content intensity=20. tint=#dark style=styles.inner>{dots}</ExpoBlur.Content>
    </NativeView.Styled>
  }
})

let make = \"PagerDots"
