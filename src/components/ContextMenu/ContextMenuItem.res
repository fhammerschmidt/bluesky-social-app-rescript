module Style = NativeStyle
module Ui = RescriptUi

type overrides = {
  onLayout: NativeEvents.layoutEvent => unit,
  accessibilityHint: string,
  accessibilityLabel: string,
  onFocus: unit => unit,
  onBlur: unit => unit,
  onPress: NativeEvents.gestureResponderEvent => unit,
  onPressIn: NativeEvents.gestureResponderEvent => unit,
  onPressOut: NativeEvents.gestureResponderEvent => unit,
  style: Style.t,
  children: React.element,
}

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

@react.componentWithProps
let make = (props: ContextMenuTypes.itemProps) => {
  let {
    ?children,
    label,
    ?unstyled,
    ?style,
    onPress,
    ?position,
    ?destructive,
    ?disabled,
    onPressIn: ?outerOnPressIn,
    onPressOut: ?outerOnPressOut,
  } = props
  let rest = JsObject.omitBabelRest(
    props,
    ["children", "label", "unstyled", "style", "onPress", "position", "destructive"],
  )
  let destructive = destructive->Option.getOr(false)
  let theme = Ui.useTheme()
  let context = ContextMenuContext.useContextMenuContext()
  let haptics = Haptics.useHaptics()
  let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
  let {
    state: pressed,
    onIn: onPressIn,
    onOut: onPressOut,
  } = UseInteractionState.useInteractionState()
  let id = React.useId()
  let {align, xOffset: menuXOffset} = ContextMenuContext.useContextMenuMenuContext()
  let {close, measurement, registerHoverable} = context
  let (layout, setLayout) = ReactState.useDataDispatchState(
    (Null.null: Null.t<NativeEvents.layout>),
  )
  let setLayout = ReactState.dispatchValue(setLayout)
  let onTouchUp = useNonReactiveCallback(() => {
    close()
    NativePressable.invokeWithoutEvent(onPress)
  })

  // Position can change after the item's own layout event, for example when
  // the complete emoji reaction bar is measured.
  ReactState.useEffect8(() => {
    switch (measurement, layout) {
    | (Null.Value(measurement), Null.Value(layout)) =>
      let yOffset = switch position {
      | Some(position) => position.y
      | None => measurement.y + measurement.height + Ui.spaceXs
      }
      let xOffset = switch position {
      | Some(position) => position.x
      | None if align == #left => measurement.x + menuXOffset
      | None => measurement.x + measurement.width - layout.width - menuXOffset
      }
      registerHoverable(
        id,
        {
          width: layout.width,
          height: layout.height,
          y: yOffset + layout.y,
          x: xOffset + layout.x,
        },
        onTouchUp,
      )
    | _ => ()
    }
    None
  }, (id, layout, measurement, registerHoverable, onTouchUp, align, menuXOffset, position))

  let itemContext = React.useMemo2((): ContextMenuContext.item => {
    disabled: disabled->Option.getOr(false),
    destructive,
  }, (disabled, destructive))
  let highlighted =
    (focused || pressed || context.hoveredMenuItem === Null.make(id)) && !itemContext.disabled
  let overrides: overrides = {
    onLayout: event => setLayout(Null.make(event.nativeEvent.layout)),
    accessibilityHint: "",
    accessibilityLabel: label,
    onFocus,
    onBlur,
    onPress: event => {
      close()
      onPress(Some(event))
    },
    onPressIn: event => {
      onPressIn()
      outerOnPressIn->Option.forEach(callback => callback(event))
      haptics.selection()
    },
    onPressOut: event => {
      onPressOut()
      outerOnPressOut->Option.forEach(callback => callback(event))
    },
    style: Style.Array([
      if unstyled->Option.getOr(false) {
        Style.False
      } else {
        Style.Array([
          Ui.flexRow,
          Ui.alignCenter,
          Ui.pxLg,
          Ui.gapSm,
          Ui.roundedMd,
          Style.Object(theme.atoms.bg_contrast_25),
          Style.Object(
            dict{"minHeight": JsValue.toUnknown(44.0), "paddingVertical": JsValue.toUnknown(10.0)},
          ),
          if highlighted {
            Style.Object(theme.atoms->Ui.bgContrast50)
          } else {
            Style.False
          },
        ])
      },
      MenuTypes.styleOrUndefined(style),
    ]),
    children: <ContextMenuContext.ItemProvider value={Null.make(itemContext)}>
      {switch children {
      | Some(child) => ReactElements.RenderChild.render(child, highlighted)
      | None => ReactElements.undefined
      }}
    </ContextMenuContext.ItemProvider>,
  }
  React.jsx(NativePressable.raw, JsObject.copyWithOverrides(rest, overrides))
}

let \"Item" = make
