module Animated = Bindings.Reanimated
module Style = Bindings.NativeStyle

type props = {
  isExpanded: bool,
  duration?: float,
  style?: Style.t,
  children?: React.element,
}

@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isWeb: bool = "IS_WEB"

let webAccordion = React.component(({isExpanded, ?duration, ?style, ?children}: props) => {
  let duration = duration->Option.getOr(300.)
  let heightValue = Animated.useSharedValue(0.)
  let withTiming = Animated.withTimingEasingValue
  let \"Easing" = Animated.easingValues
  let animatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
    let targetHeight = isExpanded ? heightValue->Animated.get : 0.
    Style.Object(
      dict{
        "height": Bindings.JsValue.toUnknown(
          withTiming(targetHeight, {duration, easing: \"Easing".out(\"Easing".cubic)}),
        ),
        "overflow": Bindings.JsValue.toUnknown("hidden"),
      },
    )
  })
  let onLayout = (e: Bindings.NativeEvents.sizeEvent) =>
    if heightValue->Animated.get == 0. {
      heightValue->Animated.set(e.nativeEvent["layout"].height)
    }
  <Animated.StyledView style={Style.Array([animatedStyle, style->Option.getOr(Style.Undefined)])}>
    <Bindings.NativeView.Layout onLayout>
      {children->Option.getOr(Bindings.ReactElements.undefined)}
    </Bindings.NativeView.Layout>
  </Animated.StyledView>
})

let mobileAccordion = React.component(({isExpanded, ?duration, ?style, ?children}: props) =>
  if !isExpanded {
    React.null
  } else {
    let duration = duration->Option.getOr(200.)
    <Animated.AccordionView
      style
      entering={Animated.fadeInUp->Animated.duration(duration)}
      exiting={Animated.fadeOutUp->Animated.duration(duration /. 2.)}
      pointerEvents={isIos ? #auto : #"box-none"}
    >
      {children->Option.getOr(Bindings.ReactElements.undefined)}
    </Animated.AccordionView>
  }
)

let make = React.component((props: props) =>
  isWeb ? React.jsx(webAccordion, props) : React.jsx(mobileAccordion, props)
)

let \"AccordionAnimation" = make
