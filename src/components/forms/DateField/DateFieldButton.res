module Style = NativeStyle

type props = {
  label: string,
  value: JsDate.value,
  placeholder?: string,
  onPress: unit => unit,
  isInvalid?: bool,
  accessibilityHint?: string,
}

@react.componentWithProps
let make = ({label, value, ?placeholder, onPress, ?isInvalid, ?accessibilityHint}: props) => {
  let {i18n} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let {
    state: pressed,
    onIn: onPressIn,
    onOut: onPressOut,
  } = UseInteractionState.useInteractionState()
  let {
    state: hovered,
    onIn: onHoverIn,
    onOut: onHoverOut,
  } = UseInteractionState.useInteractionState()
  let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
  let {chromeHover, chromeFocus, chromeError, chromeErrorHover} = TextFieldUi.useSharedInputStyles()
  let invalid = isInvalid->Option.getOr(false)
  let emptyStyle = Style.Object(dict{})
  let empty = DateFieldUtils.isEmpty(value)
  // Match the source React Compiler's independent display-text cache.
  let displayValue = React.useMemo3(
    () =>
      DateFieldUtils.isEmpty(value)
        ? placeholder->Option.map(React.string)->Option.getOr(React.null)
        : React.string(Lingui.dateInTimezone(i18n, value, {timeZone: #UTC})),
    (i18n, placeholder, value),
  )
  <NativeView.HoverRegion
    style={Style.Array([RescriptUi.relative, RescriptUi.wFull])}
    onMouseOver=?{AppEnv.isWeb ? Some(onHoverIn) : None}
    onMouseOut=?{AppEnv.isWeb ? Some(onHoverOut) : None}
  >
    <NativePressable.FocusableButton
      ariaLabel=label
      accessibilityLabel=label
      ?accessibilityHint
      onPress
      onPressIn
      onPressOut
      onFocus
      onBlur
      style={Style.Array([
        Style.Object(
          dict{
            "paddingLeft": JsValue.toUnknown(14),
            "paddingRight": JsValue.toUnknown(14),
            "borderColor": JsValue.toUnknown("transparent"),
            "borderWidth": JsValue.toUnknown(1),
          },
        ),
        RescriptUi.native(
          Style.Object(
            dict{"paddingTop": JsValue.toUnknown(10), "paddingBottom": JsValue.toUnknown(10)},
          ),
        ),
        RescriptUi.web(RescriptUi.pyMd),
        RescriptUi.flexRow,
        RescriptUi.flex1,
        RescriptUi.wFull,
        Style.Object(dict{"borderRadius": JsValue.toUnknown(10)}),
        Style.Object(RescriptUi.bgContrast50(theme.atoms)),
        RescriptUi.alignCenter,
        hovered ? chromeHover : emptyStyle,
        focused || pressed ? chromeFocus : emptyStyle,
        invalid ? chromeError : emptyStyle,
        invalid && (hovered || focused) ? chromeErrorHover : emptyStyle,
      ])}
    >
      <TextFieldUi.Icon icon=SvgIconCalendarDays.\"CalendarDays_Stroke2_Corner0_Rounded" />
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.plXs,
          Style.Object(empty ? RescriptUi.textContrastLow(theme.atoms) : theme.atoms.text),
          Style.Object(
            dict{
              "lineHeight": JsValue.toUnknown(RescriptUi.atomFontSize(RescriptUi.textMd) * 1.1875),
            },
          ),
        ])}
      >
        {displayValue}
      </RescriptUi.Text>
    </NativePressable.FocusableButton>
  </NativeView.HoverRegion>
}
