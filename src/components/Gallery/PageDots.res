module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Animated = Bindings.NativeAnimated
@module("#/env") external isWeb: bool = "IS_WEB"

let dotSize = 8.
let activeWidth = 30.
let animationDuration = 200.

module Dot = {
  type props = {active: bool, testID: string, label: string, onPress: unit => unit}

  let \"PageDot" = React.component(({active, testID, label, onPress}: props) => {
    let t = RescriptUi.useTheme()
    let {reduceMotionEnabled} = RescriptUi.useA11y()
    let (hovered, setHovered) = Bindings.ReactState.useBoolState(false)
    let width = React.useRef(Animated.value(active ? activeWidth : dotSize)).current
    React.useEffect3(() => {
      let target = active ? activeWidth : dotSize
      if reduceMotionEnabled {
        width->Animated.setValue(target)
        None
      } else {
        let animation = Animated.timing(
          width,
          {toValue: target, duration: animationDuration, useNativeDriver: false},
        )
        animation->Animated.start
        Some(() => animation->Animated.stop)
      }
    }, (active, reduceMotionEnabled, width))

    let dot =
      <Animated
        accessible=false
        style={Style.Array([
          RescriptUi.roundedFull,
          Style.Object(
            dict{
              "width": JsValue.toUnknown(width),
              "height": JsValue.toUnknown(dotSize),
              "backgroundColor": JsValue.toUnknown(
                active
                  ? t.palette.primary_500
                  : hovered
                  ? RescriptUi.contrast300(t.palette)
                  : RescriptUi.contrast200(t.palette),
              ),
            },
          ),
        ])}
      />
    if isWeb {
      <Bindings.NativePressable.HoverDot
        testID
        accessibilityRole=#button
        accessibilityLabel=label
        accessibilityHint=""
        onPress
        onHoverIn={() => setHovered(true)}
        onHoverOut={() => setHovered(false)}
        style={Style.Array([RescriptUi.pSm, RescriptUi.pxXs, RescriptUi.roundedFull])}
      >
        {dot}
      </Bindings.NativePressable.HoverDot>
    } else {
      <Bindings.NativeView.Styled testID style={Style.Array([RescriptUi.pSm, RescriptUi.pxXs])}>
        {dot}
      </Bindings.NativeView.Styled>
    }
  })

  let make = \"PageDot"
}

type props = {style?: Style.t, testID?: string}
@get external styleValue: props => Style.t = "style"

let \"PageDots" = React.component((props: props) => {
  let style = styleValue(props)
  let testID = props.testID->Option.getOr("galleryPageDots")
  let l = Lingui.useLingui().translate
  let {label, itemKeys, activeIndex, revealIndex} = GalleryContext.useGalleryContext()
  let count = itemKeys->Array.length
  if count <= 1 {
    React.null
  } else {
    let position = activeIndex + 1.
    <Bindings.NativeView.PageDots
      testID
      accessible={!isWeb}
      accessibilityRole={isWeb ? #group : #text}
      accessibilityLabel={l(
        Lingui.msg({
          message: Lingui.macroTemplate`${Lingui.Text(label)}, item ${Lingui.Number(
            position,
          )} of ${Lingui.Number(Int.toFloat(count))}`,
          comment: "Screen reader label for the carousel position. {label} is the carousel name, {position} is the 1-based number of the current item, and {count} is the total number of items.",
        }),
      )}
      accessibilityHint=""
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.ptSm,
        style,
      ])}
    >
      {React.array(
        itemKeys->Bindings.JsArray.mapWithIndex((key, index) =>
          <Dot
            key
            active={Int.toFloat(index) === activeIndex}
            testID={testID ++ "-" ++ JsValue.toString(index)}
            label={l(
              Lingui.msg({
                message: Lingui.macroTemplate`Show item ${Lingui.Number(
                  Int.toFloat(index) + 1.,
                )} of ${Lingui.Number(Int.toFloat(count))}`,
                comment: "Accessible label for a button that reveals an item in a carousel. The numbers are the 1-based item position and total item count.",
              }),
            )}
            onPress={() => revealIndex(Int.toFloat(index))}
          />
        ),
      )}
    </Bindings.NativeView.PageDots>
  }
})

let make = \"PageDots"
