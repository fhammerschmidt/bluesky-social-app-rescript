module Style = NativeStyle

type buttonType = [
  | #primary
  | #secondary
  | #default
  | #inverted
  | #"primary-outline"
  | #"secondary-outline"
  | #"primary-light"
  | #"secondary-light"
  | #"default-light"
]

type props<'result> = {
  @as("type") kind?: buttonType,
  label?: string,
  style?: Style.t,
  labelContainerStyle?: Style.t,
  labelStyle?: Style.t,
  onPress?: NativeEvents.gestureResponderEvent => 'result,
  children?: React.element,
  testID?: string,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityLabelledBy?: string,
  onAccessibilityEscape?: unit => unit,
  withLoading?: bool,
  disabled?: bool,
}

type styles = {outer: Style.t, labelContainer: Style.t}

let styles = NativeApi.StyleSheet.create(
  (
    {
      outer: Style.Object(
        dict{
          "paddingHorizontal": JsValue.toUnknown(14),
          "paddingVertical": JsValue.toUnknown(8),
          "borderRadius": JsValue.toUnknown(24),
        },
      ),
      labelContainer: Style.Object(
        dict{"flexDirection": JsValue.toUnknown("row"), "gap": JsValue.toUnknown(8)},
      ),
    }: styles
  ),
)

let background = color => Style.Object(dict{"backgroundColor": JsValue.toUnknown(color)})

let outlined = (backgroundColor, borderColor) => Style.Object(
  dict{
    "backgroundColor": JsValue.toUnknown(backgroundColor),
    "borderWidth": JsValue.toUnknown(1),
    "borderColor": JsValue.toUnknown(borderColor),
  },
)

let labelBold = (color, fontWeight) => Style.Object(
  dict{"color": JsValue.toUnknown(color), "fontWeight": JsValue.toUnknown(fontWeight)},
)

let lowContrast = palette =>
  LegacyThemeTypes.isLowContrast(palette)->JsValue.isTruthy ? Some("600") : None

let outerStyle = (kind, palette: LegacyThemeTypes.palette) =>
  switch kind {
  | #primary => background(palette.primary.background)
  | #secondary => background(palette.secondary.background)
  | #default => background(palette.default_.backgroundLight)
  | #inverted => background(palette.inverted.background)
  | #"primary-outline" => outlined(palette.default_.background, palette.primary.border)
  | #"secondary-outline" => outlined(palette.default_.background, palette.secondary.border)
  | #"primary-light" | #"secondary-light" | #"default-light" =>
    background(palette.default_.background)
  }

let labelAppearance = (kind, palette: LegacyThemeTypes.palette) =>
  switch kind {
  | #primary => (palette.primary.text, Some("600"), true)
  | #secondary => (palette.secondary.text, lowContrast(palette.secondary), true)
  | #default => (palette.default_.text, None, false)
  | #inverted => (palette.inverted.text, Some("600"), true)
  | #"primary-outline" | #"primary-light" => (
      palette.primary.textInverted,
      lowContrast(palette.primary),
      true,
    )
  | #"secondary-outline" | #"secondary-light" => (
      palette.secondary.textInverted,
      lowContrast(palette.secondary),
      true,
    )
  | #"default-light" => (palette.default_.text, lowContrast(palette.default_), true)
  }

// Deprecated legacy-shaped button; new controls use the design-system Button.
@react.componentWithProps
let make = (
  {
    ?kind,
    ?label,
    ?style,
    ?labelContainerStyle,
    ?labelStyle,
    ?onPress,
    ?children,
    ?testID,
    ?accessibilityLabel,
    ?accessibilityHint,
    ?accessibilityLabelledBy,
    ?onAccessibilityEscape,
    ?withLoading,
    ?disabled,
  }: props<'result>,
) => {
  let kind = kind->Option.getOr(#primary)
  let withLoading = withLoading->Option.getOr(false)
  let disabled = disabled->Option.getOr(false)
  let theme = ThemeContext.useTheme()
  let typeOuterStyle = React.useMemo2(() => outerStyle(kind, theme.palette), (kind, theme.palette))
  let (color, fontWeight, hasFontWeight) = labelAppearance(kind, theme.palette)
  let typeLabelStyle = React.useMemo4(() =>
    if hasFontWeight {
      labelBold(color, fontWeight)
    } else {
      Style.Object(dict{"color": JsValue.toUnknown(color)})
    }
  , (kind, color, fontWeight, hasFontWeight))
  let (isLoading, setIsLoading) = ReactState.useBoolState(false)
  let onPressWrapped = React.useCallback2(async event => {
    NativeEvents.stopGesturePropagation(event)
    NativeEvents.preventGestureDefault(event)
    if withLoading {
      setIsLoading(true)
    }
    let result = switch onPress {
    | Some(onPress) => JsValue.toUnknown(onPress(event))
    | None => JsValue.toUnknown(Nullable.undefined)
    }
    (await Promise.resolve(result))->ignore
    if withLoading {
      setIsLoading(false)
    }
  }, (onPress, withLoading))
  let getStyle = React.useCallback2((state: NativePressable.pressedState) => {
    let base = [typeOuterStyle, styles.outer, style->Option.getOr(Style.Undefined)]
    if state.pressed {
      base->Array.push(Style.Object(dict{"opacity": JsValue.toUnknown(0.6)}))->ignore
    } else if state.hovered->Option.getOr(false) {
      base->Array.push(Style.Object(dict{"opacity": JsValue.toUnknown(0.8)}))->ignore
    }
    Style.Array(base)
  }, (typeOuterStyle, style))
  let renderChildren = React.useCallback7(() => {
    switch label {
    | Some(label) if label !== "" =>
      <NativeView
        style={Style.Array([
          styles.labelContainer,
          labelContainerStyle->Option.getOr(Style.Undefined),
        ])}
      >
        {withLoading && isLoading ? <NativeControls.NumericSpinner size=12. color /> : React.null}
        <Text
          kind=#button
          style={Style.Array([typeLabelStyle, labelStyle->Option.getOr(Style.Undefined)])}
        >
          {React.string(label)}
        </Text>
      </NativeView>
    | _ => children->Option.getOr(ReactElements.undefined)
    }
  }, (children, label, withLoading, isLoading, labelContainerStyle, typeLabelStyle, labelStyle))
  <Pressable.LegacyForm
    style={NativePressable.Callback(getStyle)}
    onPress=onPressWrapped
    disabled={disabled || isLoading}
    testID
    accessibilityRole=#button
    accessibilityLabel
    accessibilityHint
    accessibilityLabelledBy
    onAccessibilityEscape
    children=renderChildren
  />
}

let \"Button" = make
