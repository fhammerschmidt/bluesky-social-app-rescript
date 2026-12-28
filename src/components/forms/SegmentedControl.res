module Style = NativeStyle

type position = ReactState.HorizontalPosition.position
type kind = [#tabs | #radio]
type size = [#small | #large]

type context = {
  @as("type") kind: kind,
  size: size,
  selectedValue: string,
  selectedPosition: Null.t<position>,
  onSelectValue: (string, Null.t<position>) => unit,
  updatePosition: position => unit,
}

type itemState = {active: bool, pressed: bool, hovered: bool, focused: bool}
let internalContext = React.createContext((Null.null: Null.t<context>))
let itemContext = React.createContext((Null.null: Null.t<itemState>))

let style = fields => Style.Object(fields)

module Slider = {
  type props = {x: float, width: float}

  @react.componentWithProps
  let make = ({x, width}: props) => {
    let theme = RescriptUi.useTheme()
    // The original production React Compiler caches the layout builder independently
    // of the measured x/width, so retain its native animation identity.
    let (layout, shadow) = React.useMemo0(() => {
      let layout = RescriptUi.nativeAnimation(
        Reanimated.easeBuilder(Reanimated.linearTransition, Reanimated.out(Reanimated.exp)),
      )
      let shadow = RescriptUi.platformAllStyles({
        web: style(dict{"boxShadow": JsValue.toUnknown("0px 2px 4px 0px #0000000D")}),
        ios: style(
          dict{
            "shadowColor": JsValue.toUnknown("#000"),
            "shadowOffset": JsValue.toUnknown({"width": 0, "height": 2}),
            "shadowOpacity": JsValue.toUnknown(13.0 / 255.0),
            "shadowRadius": JsValue.toUnknown(4),
          },
        ),
        android: style(dict{"elevation": JsValue.toUnknown(0.25)}),
      })
      (layout, shadow)
    })
    let offset = RescriptUi.platform({
      native: Style.Array([style(dict{"left": JsValue.toUnknown(x)})]),
      web: Style.Array([
        style(dict{"transform": JsValue.toUnknown([{"translateX": x}])}),
        RescriptUi.transitionTransform,
      ]),
    })
    <Reanimated.View
      ?layout
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.curveContinuous,
        style(theme.atoms.bg),
        style(
          dict{
            "top": JsValue.toUnknown(4),
            "bottom": JsValue.toUnknown(4),
            "left": JsValue.toUnknown(0),
            "width": JsValue.toUnknown(width),
            "borderRadius": JsValue.toUnknown(10),
          },
        ),
        shadow,
        offset,
      ])}
    />
  }
}

type rootProps = {
  label: string,
  @as("type") kind?: kind,
  size?: size,
  value: string,
  onChange: string => unit,
  children: React.element,
  style?: Style.t,
  accessibilityHint?: string,
}

module RootView = {
  type props = rootProps

  @react.componentWithProps
  let make = (
    {label, ?kind, ?size, value, onChange, children, style: ?inputStyle, ?accessibilityHint}: props,
  ) => {
    let theme = RescriptUi.useTheme()
    let kind = kind->Option.getOr(#radio)
    let size = size->Option.getOr(#large)
    let (selectedPosition, setSelectedPosition) = ReactState.HorizontalPosition.useState(Null.null)
    let contextValue = React.useMemo6(() => {
      kind,
      size,
      selectedValue: value,
      selectedPosition,
      onSelectValue: (value, position) => {
        onChange(value)
        position->Null.toOption->Option.forEach(position => setSelectedPosition(Set(position)))
      },
      updatePosition: position =>
        setSelectedPosition(
          Modify(
            current =>
              switch current->Null.toOption {
              | Some(currentPosition)
                if currentPosition.width === position.width &&
                  currentPosition.x === position.x => current
              | _ => Null.make(position)
              },
          ),
        ),
    }, (value, selectedPosition, setSelectedPosition, onChange, kind, size))
    <NativeView.LabeledRole
      accessibilityLabel=label
      accessibilityHint={accessibilityHint->Option.getOr("")}
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.flex1,
        RescriptUi.relative,
        RescriptUi.flexRow,
        style(RescriptUi.bgContrast50(theme.atoms)),
        style(dict{"borderRadius": JsValue.toUnknown(14)}),
        RescriptUi.curveContinuous,
        RescriptUi.pXs,
        inputStyle->Option.getOr(Style.Undefined),
      ])}
      role={kind === #tabs ? #tablist : #radiogroup}
    >
      {switch selectedPosition->Null.toOption {
      | Some({x, width}) => <Slider x width />
      | None => React.null
      }}
      {React.jsx(
        React.Context.provider(internalContext),
        {value: Null.make(contextValue), children},
      )}
    </NativeView.LabeledRole>
  }
}

let \"Root" = RootView.make

// Keep Button's original open prop forwarding while giving app-owned uses a
// checked value and event contract. Extra native/TS Button props remain intact.
type itemProps = {
  value: string,
  children: React.element,
  label: string,
  style?: Style.t,
  onPress?: RescriptUi.gestureEvent => unit,
  testID?: string,
  disabled?: bool,
  accessibilityHint?: string,
}

type haptics
@module("#/lib/haptics/Haptics") external useHaptics: unit => haptics = "useHaptics"
@send external selection: haptics => unit = "selection"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

let excluded = ["value", "style", "children", "onPress"]

module ItemView = {
  type props = itemProps

  @react.componentWithProps
  let make = (props: props) => {
    let {value, style: ?inputStyle, children, onPress: ?onPressProp} = props
    let rest = FormControlProps.omit(props, excluded)
    let haptics = useHaptics()
    let (position, setPosition) = ReactState.useNullStateValueSetter((Null.null: Null.t<position>))
    let ctx = switch React.useContext(internalContext)->Null.toOption {
    | Some(ctx) => ctx
    | None =>
      JsExn.throw(JsError.make("SegmentedControl.Item must be used within a SegmentedControl.Root"))
    }
    let active = ctx.selectedValue === value
    let needsUpdate = if active {
      switch position->Null.toOption {
      | None => Nullable.null
      | Some(position) =>
        Nullable.make(
          switch ctx.selectedPosition->Null.toOption {
          | Some(selected) => selected.x !== position.x || selected.width !== position.width
          | None => true
          },
        )
      }
    } else {
      Nullable.make(false)
    }
    let update = useNonReactiveCallback(() =>
      position->Null.toOption->Option.forEach(ctx.updatePosition)
    )
    React.useLayoutEffect2(() => {
      if needsUpdate === Nullable.make(true) {
        update()
      }
      None
    }, (needsUpdate, update))
    let onPress = React.useCallback5(event => {
      selection(haptics)
      ctx.onSelectValue(value, position)
      onPressProp->Option.forEach(callback => callback(event)->ignore)
    }, (ctx, value, position, onPressProp, haptics))
    <NativeView.PositionedLayout
      style={Style.Array([RescriptUi.flex1, RescriptUi.flexRow])}
      onLayout={event => {
        let measured = {
          ReactState.HorizontalPosition.x: event.nativeEvent.layout.x,
          width: event.nativeEvent.layout.width,
        }
        if ctx.selectedPosition === Null.null && active {
          ctx.onSelectValue(value, Null.make(measured))
        }
        setPosition(measured)
      }}
    >
      {React.jsx(
        RescriptUi.rawButton,
        FormControlProps.merge(
          dict{},
          rest,
          dict{
            "onPress": JsValue.toUnknown(onPress),
            "role": JsValue.toUnknown(ctx.kind === #tabs ? "tab" : "radio"),
            "accessibilityState": JsValue.toUnknown({"selected": active}),
            "style": JsValue.toUnknown(
              Style.Array([
                RescriptUi.flex1,
                RescriptUi.bgTransparent,
                RescriptUi.pxSm,
                RescriptUi.pyXs,
                style(dict{"minHeight": JsValue.toUnknown(ctx.size === #large ? 40 : 32)}),
                inputStyle->Option.getOr(Style.Undefined),
              ]),
            ),
            "children": JsValue.toUnknown(({pressed, hovered, focused}: RescriptUi.interaction) =>
              React.jsx(
                React.Context.provider(itemContext),
                {value: Null.make({active, pressed, hovered, focused}), children},
              )
            ),
          },
        ),
      )}
    </NativeView.PositionedLayout>
  }
}

let \"Item" = ItemView.make

let itemColor = (theme: RescriptUi.theme, state: itemState) =>
  state.active
    ? theme.atoms.text
    : state.focused || state.hovered || state.pressed
    ? theme.atoms.text_contrast_medium
    : RescriptUi.textContrastLow(theme.atoms)

type itemTextProps = {
  style?: Style.t,
  children?: React.element,
  numberOfLines?: float,
  testID?: string,
  emoji?: bool,
}

@module("#/components/Button") external rawButtonText: React.component<dict<unknown>> = "ButtonText"

module ItemTextView = {
  type props = itemTextProps

  @react.componentWithProps
  let make = (props: props) => {
    let {style: ?inputStyle} = props
    let rest = FormControlProps.omit(props, ["style"])
    let theme = RescriptUi.useTheme()
    let ctx = switch React.useContext(itemContext)->Null.toOption {
    | Some(ctx) => ctx
    | None =>
      JsExn.throw(
        JsError.make("SegmentedControl.ItemText must be used within a SegmentedControl.Item"),
      )
    }
    React.jsx(
      rawButtonText,
      FormControlProps.merge(
        dict{},
        rest,
        dict{
          "style": JsValue.toUnknown(
            Style.Array([
              RescriptUi.textCenter,
              RescriptUi.textMd,
              RescriptUi.fontMedium,
              RescriptUi.pxXs,
              style(itemColor(theme, ctx)),
              inputStyle->Option.getOr(Style.Undefined),
            ]),
          ),
        },
      ),
    )
  }
}

let \"ItemText" = ItemTextView.make

type itemIconProps = {icon: TEMPLATE.icon}

module ItemIconView = {
  type props = itemIconProps

  @react.componentWithProps
  let make = ({icon}: props) => {
    let theme = RescriptUi.useTheme()
    let ctx = switch React.useContext(itemContext)->Null.toOption {
    | Some(ctx) => ctx
    | None =>
      JsExn.throw(
        JsError.make("SegmentedControl.ItemIcon must be used within a SegmentedControl.Item"),
      )
    }
    React.jsx(
      icon,
      dict{
        "size": JsValue.toUnknown("sm"),
        "fill": JsValue.toUnknown(RescriptUi.color(itemColor(theme, ctx))),
      },
    )
  }
}

let \"ItemIcon" = ItemIconView.make
