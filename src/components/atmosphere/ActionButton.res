module Style = NativeStyle

let size = 30.0
let paddingX = 7.0

module Spacer = {
  @react.component
  let make = (~style=?) =>
    <NativeView style=?style>
      <NativeView style={Style.Object(dict{"height": JsValue.toUnknown(size)})} />
    </NativeView>
}

let \"RowSpacer" = Spacer.make

module RowView = {
  @react.component
  let make = (~style=?, ~children) =>
    <NativeView
      pointerEvents=#"box-none"
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.bottom0,
        RescriptUi.left0,
        RescriptUi.right0,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.gapSm,
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {children}
    </NativeView>
}

let \"Row" = RowView.make

type variant = [#filled | #ghost]
type pillColors = {color: string, backgroundColor: string}
type contextValue = {...pillColors, hovered: bool}
let context = React.createContext(Null.null)
ReactState.setContextDisplayName(context, "ActionButtonContext")

module Provider = {
  let make = React.Context.provider(context)
}

let useContext = () =>
  switch React.useContext(context) {
  | Null.Value(value) => value
  | Null => JsError.throwWithMessage("ActionButton parts must be rendered inside a Root")
  }

type paletteColor = [
  | #contrast_50
  | #contrast_100
  | #contrast_200
  | #primary_50
  | #primary_100
  | #primary_200
  | #primary_300
  | #primary_700
  | #primary_800
  | #primary_900
]

type colorKeys = {
  rest: paletteColor,
  hover: paletteColor,
  activeRest: paletteColor,
  activeHover: paletteColor,
  activeText: paletteColor,
}

@get_index external colorAt: (RescriptUi.palette, paletteColor) => string = ""

let themeColors = theme =>
  switch RescriptUi.themeName(theme) {
  | "light" => {
      rest: #contrast_50,
      hover: #contrast_100,
      activeRest: #primary_50,
      activeHover: #primary_100,
      activeText: #primary_700,
    }
  | "dark" => {
      rest: #contrast_100,
      hover: #contrast_200,
      activeRest: #primary_100,
      activeHover: #primary_200,
      activeText: #primary_800,
    }
  | _ => {
      rest: #contrast_100,
      hover: #contrast_200,
      activeRest: #primary_200,
      activeHover: #primary_300,
      activeText: #primary_900,
    }
  }

module Pill = {
  @react.component
  let make = (~variant, ~active, ~hovered, ~colors: option<pillColors>=?, ~children) => {
    let theme = RescriptUi.useTheme()
    let reducedMotion = Reanimated.useReducedMotion()
    let keys = themeColors(theme)
    let color = if active {
      colorAt(theme.palette, keys.activeText)
    } else if hovered {
      RescriptUi.color(theme.atoms.text)
    } else {
      RescriptUi.color(theme.atoms.text_contrast_medium)
    }
    let restBackground = colorAt(theme.palette, active ? keys.activeRest : keys.rest)
    let hoverBackground = colorAt(theme.palette, active ? keys.activeHover : keys.hover)
    let (color, backgroundColor) = switch colors {
    | Some(custom) => (
        custom.color,
        hovered ? RescriptUi.alpha(custom.backgroundColor, 0.85) : custom.backgroundColor,
      )
    | None if variant === #ghost => (color, hovered ? restBackground : "transparent")
    | None => (color, hovered ? hoverBackground : restBackground)
    }
    <Provider value={Null.make({color, backgroundColor, hovered})}>
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.justifyCenter,
          RescriptUi.roundedFull,
          Style.Object(
            dict{
              "height": JsValue.toUnknown(size),
              "minWidth": JsValue.toUnknown(size),
              "paddingHorizontal": JsValue.toUnknown(paddingX),
              "backgroundColor": JsValue.toUnknown(backgroundColor),
            },
          ),
          reducedMotion
            ? Style.False
            : RescriptUi.web(
                Style.Array([RescriptUi.transitionColor, RescriptUi.transitionTimingDefault]),
              ),
        ])}
      >
        {children}
      </NativeView>
    </Provider>
  }
}

// The menu trigger forwards native Button props including accessibility,
// event handlers and ref. The public ReScript contract types the fields
// owned by this component; the untouched rest remains at the foreign ABI.
type props = {
  ref?: ReactRef.t<NativeView.node>,
  variant?: variant,
  active?: bool,
  hitSlop?: NativeEvents.hitSlopInput,
  colors?: pillColors,
  style?: Style.t,
  children: React.element,
  testID?: string,
  label: string,
  onPress?: NativeEvents.gestureResponderEvent => unit,
  onFocus?: unit => unit,
  onBlur?: unit => unit,
  onPressIn?: unit => unit,
  onPressOut?: unit => unit,
  onMouseEnter?: unit => unit,
  onMouseLeave?: unit => unit,
  onKeyDown?: NativeEvents.keyEvent => unit,
  onPointerDown?: NativeEvents.gestureResponderEvent => unit,
  accessibilityLabel?: string,
  accessibilityRole?: string,
  id?: string,
  @as("type") buttonType?: [#button],
  @as("data-disabled") dataDisabled?: bool,
  @as("data-state") dataState?: string,
  @as("aria-controls") ariaControls?: string,
  @as("aria-haspopup") ariaHasPopup?: bool,
  @as("aria-expanded") ariaExpanded?: bool,
  disabled?: bool,
  tabIndex?: int,
  accessibilityHint?: string,
}

type interaction = {interacting: bool}

module RootView = {
  @react.componentWithProps
  let make = (
    {
      ?ref,
      ?variant,
      ?active,
      ?hitSlop,
      ?colors,
      ?style,
      children,
      ?testID,
      label,
      ?onPress,
    } as props: props,
  ) => {
    let variant = variant->Option.getOr(#filled)
    let active = active->Option.getOr(false)
    switch onPress {
    | None =>
      <NativeView
        testID=?testID accessible=true accessibilityLabel=label accessibilityHint="" style=?style
      >
        <Pill variant active hovered=false colors=?colors>{children}</Pill>
      </NativeView>
    | Some(_) =>
      let hitSlop = hitSlop->Option.getOr(NativeEvents.Pixels(8.0))
      let rest = JsObject.omitBabelRest(
        props,
        ["ref", "variant", "active", "hitSlop", "colors", "style", "children"],
      )
      let render = (state: interaction) =>
        <Pill variant active hovered=state.interacting colors=?colors>{children}</Pill>
      let buttonProps = JsObject.assignThree(
        dict{},
        dict{
          "ref": JsValue.toUnknown(ref),
          "hitSlop": JsValue.toUnknown(hitSlop),
          "style": JsValue.toUnknown(style),
        },
        rest,
        dict{"children": JsValue.toUnknown(render)},
      )
      React.jsx(RescriptUi.rawButton, buttonProps)
    }
  }
}

let \"Root" = RootView.make

type motion = {rest: option<Style.t>, hovered: option<Style.t>}

module IconView = {
  @react.component
  let make = (~icon: React.component<dict<unknown>>, ~motion=?) => {
    let {color, hovered} = useContext()
    let reducedMotion = Reanimated.useReducedMotion()
    let style = switch motion {
    | Some(motion) if !reducedMotion =>
      RescriptUi.web(
        Style.Array([
          motion.rest->Option.getOr(Style.Undefined),
          hovered ? motion.hovered->Option.getOr(Style.Undefined) : Style.False,
        ]),
      )
    | _ => Style.Undefined
    }
    <NativeView style=?{Style.optionalProp(style)}>
      {React.jsx(icon, dict{"size": JsValue.toUnknown("sm"), "fill": JsValue.toUnknown(color)})}
    </NativeView>
  }
}

let \"Icon" = IconView.make

module Label = {
  @react.component
  let make = (~children, ~style=?) => {
    let {color} = useContext()
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.mlXs,
        RescriptUi.textSm,
        RescriptUi.fontMedium,
        Style.Object(
          dict{"marginRight": JsValue.toUnknown(3.0), "color": JsValue.toUnknown(color)},
        ),
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {children}
    </RescriptUi.Text>
  }
}

let \"Text" = Label.make

module CountView = {
  @react.component
  let make = (~children: string) =>
    <Label style={Style.Object(dict{"fontVariant": JsValue.toUnknown(["tabular-nums"])})}>
      {React.string(children)}
    </Label>
}

let \"Count" = CountView.make

module Faces = {
  @react.component
  let make = (~profiles, ~count=?) => {
    let {backgroundColor} = useContext()
    <FacePile
      profiles
      count=?count
      size=22.0
      borderColor=backgroundColor
      style={Style.Object(
        dict{"marginLeft": JsValue.toUnknown(5.0), "marginRight": JsValue.toUnknown(-2.0)},
      )}
    />
  }
}

let \"FacePile" = Faces.make
