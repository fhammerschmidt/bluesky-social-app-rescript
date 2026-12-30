module Style = NativeStyle
module Ui = RescriptUi
module Events = NativeEvents
type variant = ButtonStyles.variant
type color = ButtonStyles.color
type size = ButtonStyles.size
type shape = ButtonStyles.shape

type variants = {variant?: variant, color?: color, size?: size, shape?: shape}
type interaction = {hovered: bool, focused: bool, pressed: bool}
type context = {...variants, ...interaction, disabled: bool, interacting: bool}

let context: React.Context.t<context> = React.createContext({
  hovered: false,
  focused: false,
  pressed: false,
  disabled: false,
  interacting: false,
})

ReactState.setContextDisplayName(context, "ButtonContext")
let useButtonContext = () => React.useContext(context)

module Provider = {
  let make = React.Context.provider(context)
}

type gesture = Events.gestureResponderEvent => unit
type hover = Events.mouseEvent => unit
type focus = Events.targetedEvent => unit

type pressable = {
  disabled?: bool,
  onPress?: gesture,
  testID?: string,
  onLongPress?: gesture,
  hitSlop?: Events.hitSlopInput,
  onHoverIn?: hover,
  onHoverOut?: hover,
  onPressIn?: gesture,
  onPressOut?: gesture,
  onFocus?: focus,
  onBlur?: focus,
  tabIndex?: int,
  onAccessibilityAction?: Events.accessibilityActionEvent => unit,
  onAccessibilityEscape?: unit => unit,
  role?: [#button | #link | #menuitem | #tab | #listitem],
  href?: string,
  dataSet?: NativeView.dataSet,
  accessible?: bool,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityRole?: string,
  accessibilityState?: Events.accessibilityState,
  accessibilityValue?: Events.accessibilityValue,
  accessibilityActions?: array<Events.accessibilityActionInfo>,
}

type pressDefaults = {role: [#button], accessibilityHint: option<string>}

type pressOverrides = {
  ref: ReactRef.t<NativeView.node>,
  @as("aria-label") ariaLabel: string,
  @as("aria-pressed") ariaPressed: bool,
  accessibilityLabel: string,
  disabled: bool,
  accessibilityState: Events.accessibilityState,
  style: Style.t,
  onPressIn: gesture,
  onPressOut: gesture,
  onHoverIn: hover,
  onHoverOut: hover,
  onFocus: focus,
  onBlur: focus,
  children: React.element,
}

type pressRender = {...pressDefaults, ...pressOverrides}
@module("react-native") external pressableComponent: React.component<pressRender> = "Pressable"

@val @scope("Object")
external pressProps: (pressDefaults, dict<unknown>, pressOverrides) => pressRender = "assign"

type commonProps = {
  ...variants,
  ...pressable,
  label: string,
  style?: Style.t,
  hoverStyle?: Style.t,
  @as("PressableComponent") pressableComponent?: React.component<pressRender>,
  ref?: ReactRef.t<NativeView.node>,
}

type props = {...commonProps, children: ReactElements.RenderChild.t<context>}
type nodeProps = {...commonProps, children: React.element}

let button = (props: props, ref: ReactRef.t<NativeView.node>) => {
  let {
    children,
    ?variant,
    ?color,
    ?size,
    ?shape,
    label,
    ?disabled,
    ?style,
    ?hoverStyle,
    pressableComponent: ?component,
    onPressIn: ?outerPressIn,
    onPressOut: ?outerPressOut,
    onHoverIn: ?outerHoverIn,
    onHoverOut: ?outerHoverOut,
    onFocus: ?outerFocus,
    onBlur: ?outerBlur,
  } = props
  let rest = JsObject.omitBabelRest(
    props,
    [
      "children",
      "variant",
      "color",
      "size",
      "shape",
      "label",
      "disabled",
      "style",
      "hoverStyle",
      "PressableComponent",
      "onPressIn",
      "onPressOut",
      "onHoverIn",
      "onHoverOut",
      "onFocus",
      "onBlur",
    ],
  )
  let variant = switch (variant, color) {
  | (None, Some(_)) => Some(#solid)
  | _ => variant
  }
  let shape = shape->Option.getOr(#default)
  let disabled = disabled->Option.getOr(false)
  let theme = Ui.useTheme()
  let (state, setState) = React.useState(() => {hovered: false, focused: false, pressed: false})
  let onPressIn = React.useCallback2(event => {
    setState(state => {...state, pressed: true})
    outerPressIn->Option.forEach(press => press(event))
    ()
  }, (setState, outerPressIn))
  let onPressOut = React.useCallback2(event => {
    setState(state => {...state, pressed: false})
    outerPressOut->Option.forEach(press => press(event))
    ()
  }, (setState, outerPressOut))
  let onHoverIn = React.useCallback2(event => {
    setState(state => {...state, hovered: true})
    outerHoverIn->Option.forEach(hover => hover(event))
    ()
  }, (setState, outerHoverIn))
  let onHoverOut = React.useCallback2(event => {
    setState(state => {...state, hovered: false})
    outerHoverOut->Option.forEach(hover => hover(event))
    ()
  }, (setState, outerHoverOut))
  let onFocus = React.useCallback2(event => {
    setState(state => {...state, focused: true})
    outerFocus->Option.forEach(focus => focus(event))
    ()
  }, (setState, outerFocus))
  let onBlur = React.useCallback2(event => {
    setState(state => {...state, focused: false})
    outerBlur->Option.forEach(focus => focus(event))
    ()
  }, (setState, outerBlur))
  let {baseStyles, hoverStyles} = React.useMemo6(
    () => ButtonStyles.get(theme, variant, color, size, shape, disabled),
    (theme, variant, color, size, shape, disabled),
  )
  let value = React.useMemo6(() => {
    ?variant,
    ?color,
    ?size,
    shape,
    hovered: state.hovered,
    focused: state.focused,
    pressed: state.pressed,
    interacting: state.hovered || state.focused || state.pressed,
    disabled,
  }, (state, variant, color, size, shape, disabled))
  let renderedChildren = React.useMemo2(
    () => ReactElements.RenderChild.render(children, value),
    (children, value),
  )
  let style = [
    Ui.flexRow,
    Ui.alignCenter,
    Ui.justifyCenter,
    Ui.curveContinuous,
    Style.Array(baseStyles),
    style->Option.getOr(Style.Undefined),
  ]
  let style = if state.hovered || state.pressed {
    Array.concat(style, [Style.Array(hoverStyles), hoverStyle->Option.getOr(Style.Undefined)])
  } else {
    style
  }
  React.jsx(
    component->Option.getOr(pressableComponent),
    pressProps(
      {role: #button, accessibilityHint: None},
      rest,
      {
        ref,
        ariaLabel: label,
        ariaPressed: state.pressed,
        accessibilityLabel: label,
        disabled,
        accessibilityState: {disabled: disabled},
        style: Style.Array(style),
        onPressIn,
        onPressOut,
        onHoverIn,
        onHoverOut,
        onFocus,
        onBlur,
        children: <Provider value>{renderedChildren}</Provider>,
      },
    ),
  )
}

let buttonComponent = ReactState.forwardRefWithRefs(button)
ReactState.setComponentDisplayName(buttonComponent, "Button")
let \"Button" = buttonComponent
// Both typed views refer directly to the same native forwardRef component.
@module("#/components/Button") external make: React.component<nodeProps> = "Button"

module Async = {
  type props = {
    ...variants,
    label: string,
    onPress: unit => promise<unit>,
    accessibilityHint?: string,
    disabled?: bool,
    style?: Style.t,
    testID?: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Render = {
  @module("#/components/Button") external make: React.component<props> = "Button"
}

type buttonProps = props

let useSharedButtonTextStyles = () => {
  let theme = Ui.useTheme()
  let {?variant, ?color, disabled, ?size} = useButtonContext()
  React.useMemo5(
    () => ButtonStyles.text(theme, variant, color, size, disabled),
    (theme, variant, color, size, disabled),
  )
}

module Text = {
  type props = {
    ...variants,
    disabled?: bool,
    style?: Style.t,
    children?: React.element,
    emoji?: bool,
    numberOfLines?: float,
    maxFontSizeMultiplier?: float,
    allowFontScaling?: bool,
    testID?: string,
    selectable?: bool,
    accessibilityHint?: string,
    accessibilityLabel?: string,
  }

  type renderProps = {style: Style.t, children: React.element}
  @val @scope("Object") external textProps: (dict<unknown>, renderProps) => renderProps = "assign"
  @module("#/components/Typography") external text: React.component<renderProps> = "Text"

  @react.componentWithProps
  let make = (props: props) => {
    let {?children, ?style} = props
    let rest = JsObject.omitBabelRest(props, ["children", "style"])
    let textStyles = useSharedButtonTextStyles()
    React.jsx(
      text,
      textProps(
        rest,
        {
          style: Style.Array([
            Ui.textCenter,
            Style.Object(textStyles),
            style->Option.getOr(Style.Undefined),
          ]),
          children: children->Option.getUnsafe,
        },
      ),
    )
  }
}

let \"ButtonText" = Text.make

type iconSize = [#"2xs" | #xs | #sm | #md | #lg | #xl | #"2xl" | #"3xl" | #"4xl"]
@get external styleColor: dict<unknown> => option<string> = "color"

module Icon = {
  type props = {icon: TEMPLATE.icon, size?: iconSize, position?: [#left | #right]}

  @react.componentWithProps
  let make = ({icon, ?size}: props) => {
    let {size: ?buttonSize, shape: ?buttonShape} = useButtonContext()
    let textStyles = useSharedButtonTextStyles()
    let (iconSize, containerSize, negativeMargin) = React.useMemo3(() => {
      let buttonSize = buttonSize->Option.getOr(#small)
      let shorthand = size->Option.getOr(
        switch buttonSize {
        | #large => #md
        | #medium | #small => #sm
        | #tiny => #xs
        },
      )
      let iconSize = switch shorthand {
      | #"2xs" => 8.
      | #xs => 12.
      | #sm => 16.
      | #md => 18.
      | #lg => 24.
      | #xl => 28.
      | #"2xl" => 32.
      | #"3xl" => 40.
      | #"4xl" => 48.
      }
      let container = switch buttonSize {
      | #large => 20.
      | #medium | #small => 17.
      | #tiny => 15.
      }
      let margin = buttonShape === Some(#default) ? (buttonSize === #tiny ? -1. : -2.) : 0.
      (iconSize, container, margin)
    }, (buttonSize, buttonShape, size))
    <NativeView
      style={Style.Array([
        Ui.z20,
        Style.Object(
          dict{
            "width": JsValue.toUnknown(size === Some(#"2xs") ? 10. : containerSize),
            "height": JsValue.toUnknown(containerSize),
            "marginLeft": JsValue.toUnknown(negativeMargin),
            "marginRight": JsValue.toUnknown(negativeMargin),
          },
        ),
      ])}
    >
      <NativeView
        style={Style.Array([
          Ui.absolute,
          Style.Object(
            dict{
              "width": JsValue.toUnknown(iconSize),
              "height": JsValue.toUnknown(iconSize),
              "top": JsValue.toUnknown("50%"),
              "left": JsValue.toUnknown("50%"),
              "transform": JsValue.toUnknown([
                dict{"translateX": -iconSize / 2.},
                dict{"translateY": -iconSize / 2.},
              ]),
            },
          ),
        ])}
      >
        {React.jsx(
          icon,
          dict{
            "width": JsValue.toUnknown(iconSize),
            "style": JsValue.toUnknown(
              Style.Array([
                Style.Object(
                  dict{
                    "color": JsValue.toUnknown(textStyles->styleColor),
                    "pointerEvents": JsValue.toUnknown("none"),
                  },
                ),
              ]),
            ),
          },
        )}
      </NativeView>
    </NativeView>
  }
}

let \"ButtonIcon" = Icon.make

module StackedInnerText = {
  type props = {children: React.element, icon: TEMPLATE.icon}

  @react.componentWithProps
  let make = ({children, icon}: props) => {
    let textStyles = useSharedButtonTextStyles()
    <>
      {React.jsx(
        icon,
        dict{"width": JsValue.toUnknown(24), "fill": JsValue.toUnknown(textStyles->styleColor)},
      )}
      <Text>{children}</Text>
    </>
  }
}

module Stacked = {
  type props = {
    ...pressable,
    label: string,
    color?: color,
    style?: Style.t,
    children: React.element,
    icon: TEMPLATE.icon,
  }

  type overrides = {size: size, style: Style.t, children: ReactElements.RenderChild.t<context>}
  // The actual Button contract owns these fields, while the rest are the supported native pressable props.
  @val @scope("Object") external renderProps: (dict<unknown>, overrides) => buttonProps = "assign"

  @react.componentWithProps
  let make = (props: props) => {
    let {children, icon, ?style} = props
    let rest = JsObject.omitBabelRest(props, ["children"])
    React.jsx(
      buttonComponent,
      renderProps(
        rest,
        {
          size: #tiny,
          style: Style.Array([
            Ui.flexCol,
            Style.Object(
              dict{
                "height": JsValue.toUnknown(72),
                "paddingHorizontal": JsValue.toUnknown(16),
                "borderRadius": JsValue.toUnknown(20),
                "gap": JsValue.toUnknown(4),
              },
            ),
            style->Option.getOr(Style.Undefined),
          ]),
          children: ReactElements.RenderChild.node(
            <StackedInnerText icon>{children}</StackedInnerText>,
          ),
        },
      ),
    )
  }
}

let \"StackedButton" = Stacked.make
