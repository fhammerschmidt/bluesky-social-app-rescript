module Style = NativeStyle
module RenderChild = ReactElements.RenderChild

type buttonContext = {
  hovered: bool,
  focused: bool,
  pressed: bool,
  disabled: bool,
  interacting: bool,
  variant?: [#solid | #outline | #ghost],
  color?: [
    | #primary
    | #secondary
    | #secondary_inverted
    | #negative
    | #primary_subtle
    | #negative_subtle
  ],
  size?: [#tiny | #small | #medium | #large],
  shape?: [#round | #square | #rectangular | #default],
}

type props = {
  ref?: ReactRef.t<NativeView.node>,
  onPress?: NativeEvents.gestureResponderEvent => unknown,
  onLongPress?: NativeEvents.gestureResponderEvent => unknown,
  children: RenderChild.t<buttonContext>,
  big?: bool,
  active?: bool,
  activeColor?: string,
  color?: string,
  hitSlop?: NativeEvents.insets,
  label: string,
  testID?: string,
  disabled?: bool,
  style?: Style.t,
  hoverStyle?: Style.t,
}

type iconProps = {
  icon: TEMPLATE.icon,
  style?: Style.t,
  fill?: string,
  width?: float,
  height?: float,
}

type textProps = {style?: Style.t, children?: React.element, testID?: string}

type context = {big?: bool, active?: bool, color?: Style.t}

@obj
external contextValue: (
  ~big: Nullable.t<bool>,
  ~active: Nullable.t<bool>,
  ~color: Style.t,
) => context = ""

@get external rawBig: context => Nullable.t<bool> = "big"
@get external rawActive: context => Nullable.t<bool> = "active"
@get external contextColor: context => Style.t = "color"
let context = React.createContext(({}: context))
ReactElements.setContextDisplayName(context, "PostControlContext")

let \"DEFAULT_HITSLOP": NativeEvents.hitSlop = {top: 5.0, bottom: 10.0, left: 10.0, right: 10.0}
@get external rawRef: props => Nullable.t<ReactRef.t<NativeView.node>> = "ref"

@get
external rawOnPress: props => Nullable.t<NativeEvents.gestureResponderEvent => unknown> = "onPress"

@get
external rawOnLongPress: props => Nullable.t<NativeEvents.gestureResponderEvent => unknown> =
  "onLongPress"

@get external propBig: props => Nullable.t<bool> = "big"
@get external propActive: props => Nullable.t<bool> = "active"
@get external activeColor: props => Nullable.t<string> = "activeColor"
@get external rawHitSlop: dict<unknown> => Nullable.t<NativeEvents.insets> = "hitSlop"
@get external iconStyle: iconProps => Style.t = "style"
@get external textStyle: textProps => Style.t = "style"

type haptics
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
@send external tap: haptics => unknown = "tap"
@send external longPress: haptics => unknown = "longPress"
@module("#/alf") @scope("atoms") external userSelectNone: Style.t = "user_select_none"
@module("#/components/Button") external button: React.component<dict<unknown>> = "Button"
@module("#/components/Typography") external text: React.component<dict<unknown>> = "Text"

let \"PostControlButton" = React.component((props: props) => {
  let ref = rawRef(props)
  let onPress = rawOnPress(props)
  let onLongPress = rawOnLongPress(props)
  let children = props.children
  let big = propBig(props)
  let active = propActive(props)
  let activeColor = activeColor(props)
  let rest = JsObject.omitBabelRest(
    props,
    ["ref", "onPress", "onLongPress", "children", "big", "active", "activeColor"],
  )
  let theme = RescriptUi.useTheme()
  let haptics = useHaptics()
  let resolvedColor = switch activeColor {
  | Nullable.Value(color) if JsValue.isTruthy(color) && JsValue.isTruthy(active) => color
  | _ => RescriptUi.contrast500(theme.palette)
  }
  let color = React.useMemo1(
    () => Style.Object(dict{"color": JsValue.toUnknown(resolvedColor)}),
    [resolvedColor],
  )
  let contextValue = React.useMemo3(() => contextValue(~big, ~active, ~color), (big, active, color))
  let style = React.useMemo0(() => Style.Array([
    RescriptUi.flexRow,
    RescriptUi.alignCenter,
    RescriptUi.gapXs,
    RescriptUi.bgTransparent,
    Style.Object(dict{"padding": JsValue.toUnknown(5)}),
  ]))
  let handlePress = React.useMemo2(() =>
    switch onPress {
    | Nullable.Value(press) if JsValue.isTruthy(press) =>
      Some(
        event => {
          tap(haptics)->ignore
          press(event)->ignore
        },
      )
    | _ => None
    }
  , (onPress, haptics))
  let handleLongPress = React.useMemo2(() =>
    switch onLongPress {
    | Nullable.Value(press) if JsValue.isTruthy(press) =>
      Some(
        event => {
          longPress(haptics)->ignore
          press(event)->ignore
        },
      )
    | _ => None
    }
  , (onLongPress, haptics))
  let hitSlop = rawHitSlop(rest)
  let mergedHitSlop = React.useMemo1(
    () =>
      JsObject.assignTwo(
        dict{},
        \"DEFAULT_HITSLOP",
        JsValue.isTruthy(hitSlop) ? JsValue.toUnknown(hitSlop) : JsValue.toUnknown(dict{}),
      ),
    [hitSlop],
  )
  let wrapped = React.useMemo2(
    () =>
      RenderChild.wrap(
        children,
        child => React.jsx(React.Context.provider(context), {value: contextValue, children: child}),
      ),
    (children, contextValue),
  )
  React.jsx(
    button,
    JsObject.assignTwo(
      dict{
        "ref": JsValue.toUnknown(ref),
        "onPress": JsValue.toUnknown(handlePress),
        "onLongPress": JsValue.toUnknown(handleLongPress),
        "style": JsValue.toUnknown(style),
        "hoverStyle": JsValue.toUnknown(theme.atoms.bg_contrast_25),
        "shape": JsValue.toUnknown("round"),
        "variant": JsValue.toUnknown("ghost"),
        "color": JsValue.toUnknown("secondary"),
      },
      rest,
      dict{"hitSlop": JsValue.toUnknown(mergedHitSlop), "children": JsValue.toUnknown(wrapped)},
    ),
  )
})

let make = \"PostControlButton"

let \"PostControlButtonIcon" = React.component((props: iconProps) => {
  let icon = props.icon
  let style = iconStyle(props)
  let rest = JsObject.omitBabelRest(props, ["icon", "style"])
  let ctx = React.useContext(context)
  let big = rawBig(ctx)
  let color = contextColor(ctx)
  React.jsx(
    icon,
    JsObject.assignTwo(
      dict{"style": JsValue.toUnknown(Style.Array([color, RescriptUi.pointerEventsNone, style]))},
      rest,
      dict{"width": JsValue.toUnknown(JsValue.isTruthy(big) ? 22 : 18)},
    ),
  )
})

let \"PostControlButtonText" = React.component((props: textProps) => {
  let style = textStyle(props)
  let rest = JsObject.omitBabelRest(props, ["style"])
  let ctx = React.useContext(context)
  let big = rawBig(ctx)
  let active = rawActive(ctx)
  let color = contextColor(ctx)
  let activeStyle = JsValue.isTruthy(active)
    ? JsValue.toUnknown(RescriptUi.fontSemiBold)
    : JsValue.toUnknown(active)
  React.jsx(
    text,
    JsObject.assignOne(
      dict{
        "style": JsValue.toUnknown([
          JsValue.toUnknown(color),
          JsValue.toUnknown(userSelectNone),
          JsValue.toUnknown(JsValue.isTruthy(big) ? RescriptUi.textMd : RescriptUi.textSm),
          activeStyle,
          JsValue.toUnknown(
            dict{
              "includeFontPadding": JsValue.toUnknown(false),
              "textAlignVertical": JsValue.toUnknown("center"),
            },
          ),
          JsValue.toUnknown(style),
        ]),
      },
      rest,
    ),
  )
})
