module Animated = Bindings.Reanimated
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView

type props = {
  item: GroupSystemMessages.item,
  expanded: bool,
  onToggle: string => unit,
  relatedProfiles: GetSystemMessageInfo.relatedProfiles,
}

type pressableState = {expanded: bool}

module Pressable = {
  type props = {
    testID: string,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityState: pressableState,
    hitSlop: Ui.hitSlop,
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

type rotate = {rotate: string}
@get external groupItems: GroupSystemMessages.item => array<SystemMessageItem.item> = "items"
@get external childKey: SystemMessageItem.item => string = "key"
let animationDurationMs = 200.0

let \"SystemMessageGroup" = (props: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let expanded = props.expanded
  let items = props.item->groupItems
  let count = items->Array.length->Int.toFloat
  let label = Lingui.pluralText(count, {one: "# chat update", other: "# chat updates"})

  let timing = Animated.withTimingValue
  let rotation = Animated.useDerivedValue(@directive("'worklet'") () =>
    timing(expanded ? -180.0 : 0.0, {duration: animationDurationMs})
  )
  let chevronStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "transform": JsValue.toUnknown([
        {rotate: `${Float.toString(rotation->Animated.getDerived)}deg`},
      ]),
    },
  ))
  <View>
    <Pressable
      testID="systemMessageGroupToggle"
      accessibilityRole=#button
      accessibilityLabel={label}
      accessibilityHint={expanded
        ? l(Lingui.msg({message: "Hide group chat updates"}))
        : l(Lingui.msg({message: "Show group chat updates"}))}
      accessibilityState={{expanded: expanded}}
      hitSlop={Ui.hitSlop10}
      onPress={() => props.onToggle(props.item.key)}
      style={Style.Array([
        Ui.wFull,
        Ui.flexRow,
        Ui.alignCenter,
        Ui.justifyCenter,
        Ui.pxMd,
        Ui.mtMd,
      ])}
    >
      <Ui.Text
        style={Style.Array([
          Ui.textXs,
          Ui.textCenter,
          Style.Object(t.atoms.text_contrast_medium),
          Style.Object(
            dict{
              "includeFontPadding": JsValue.toUnknown(false),
              "textAlignVertical": JsValue.toUnknown("center"),
            },
          ),
        ])}
      >
        {React.string(label)}
      </Ui.Text>
      <Animated.View style={Style.Array([Ui.ml2xs, chevronStyle])}>
        {React.jsx(
          SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("xs"),
            "style": JsValue.toUnknown(t.atoms.text_contrast_medium),
          },
        )}
      </Animated.View>
    </Pressable>
    <Animated.View layout={Animated.linearTransition->Animated.duration(animationDurationMs)}>
      {expanded
        ? items
          ->Array.map(child =>
            React.jsxKeyed(
              Animated.View.make,
              {
                entering: Animated.fadeIn->Animated.duration(animationDurationMs),
                exiting: Animated.fadeOut->Animated.duration(animationDurationMs),
                children: React.jsx(
                  SystemMessageItem.\"SystemMessageItem",
                  {item: child, relatedProfiles: props.relatedProfiles},
                ),
              },
              ~key=child->childKey,
              (),
            )
          )
          ->React.array
        : React.null}
    </Animated.View>
  </View>
}

let \"SystemMessageGroup" = React.component(\"SystemMessageGroup")
