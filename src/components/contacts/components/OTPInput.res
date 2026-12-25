module Style = NativeStyle
module Lingui = Bindings.Lingui

type props = {
  label: string,
  value: string,
  onChange: string => unit,
  ref?: ReactRef.t<NativeTextInput.target>,
  numberOfDigits?: float,
  onComplete: Nullable.t<string => unit>,
}

let \"OTPInput" = React.component((
  {label, value, onChange, ?ref, ?numberOfDigits, onComplete}: props,
) => {
  let numberOfDigits = numberOfDigits->Option.getOr(6.)
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let innerRef = React.useRef(Nullable.null)
  let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
  let (selection, setSelection) = NativeTextInput.NumericCode.useSelectionState({
    start: 0.,
    end: 0.,
  })
  let focus = () =>
    switch innerRef.current {
    | Nullable.Value(input) => NativeTextInput.focus(input)
    | _ => ()
    }
  let onChangeText = text => {
    let text = text->String.replaceRegExp(/[^0-9]/g, "")->JsString.slice(0., numberOfDigits)
    onChange(text)
    if text->String.length->Int.toFloat === numberOfDigits {
      switch onComplete {
      | Nullable.Value(complete) => complete(text)
      | _ => ()
      }
      switch innerRef.current {
      | Nullable.Value(input) => NativeTextInput.blur(input)
      | _ => ()
      }
    }
  }
  let onSelectionChange = (evt: NativeTextInput.NumericCode.selectionEvent) =>
    setSelection(evt.nativeEvent.selection)
  let bg = RescriptUi.bgContrast50(t.atoms)
  <NativePressable
    accessibilityLabel={l(Lingui.msgTag`Focus code input`)}
    accessibilityRole=#button
    accessibilityHint=""
    style={Style.Array([RescriptUi.wFull, RescriptUi.relative])}
    onPress={() => {
      focus()
      // Clear through controlled state so the visible digit row is also cleared.
      onChange("")
    }}
  >
    <NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.flexRow, RescriptUi.gapSm])}>
      {React.array(
        value
        ->JsString.padEnd(numberOfDigits, " ")
        ->Array.fromString
        ->Array.mapWithIndex((digit, index) => {
          let position = index->Int.toFloat
          let selected =
            focused && (
              selection.start === selection.end
                ? selection.start === position
                : position >= selection.start && position < selection.end
            )
          <NativeView
            key={index->Int.toString}
            style={Style.Array([
              RescriptUi.flex1,
              RescriptUi.alignCenter,
              RescriptUi.justifyCenter,
              Style.Object(bg),
              Style.Object(
                dict{
                  "height": JsValue.toUnknown(64.),
                  "borderWidth": JsValue.toUnknown(1.),
                  "borderRadius": JsValue.toUnknown(10.),
                  "borderColor": JsValue.toUnknown(
                    selected ? t.palette.primary_500 : RescriptUi.backgroundColor(bg),
                  ),
                },
              ),
            ])}
          >
            <RescriptUi.Text
              style={Style.Array([RescriptUi.text2xl, RescriptUi.textCenter, RescriptUi.fontBold])}
            >
              {React.string(digit)}
            </RescriptUi.Text>
          </NativeView>
        }),
      )}
    </NativeView>
    <NativeTextInput.NumericCode
      onLayout={ContactDiscoveryUi.isIos ? Some(() => Timer.setTimeout(focus, 100.)) : None}
      autoFocus=ContactDiscoveryUi.isAndroid
      accessible=true
      accessibilityLabel=label
      accessibilityHint=""
      accessibilityRole=#text
      ref={ReactRefInterop.mergeRefs(
        switch ref {
        | Some(ref) if JsValue.isTruthy(ref) => [ref, ReactRef.Object(innerRef)]
        | _ => [ReactRef.Object(innerRef)]
        },
      )}
      value
      onChangeText
      onSelectionChange
      keyboardAppearance=t.scheme
      inputMode=#numeric
      keyboardType=#"number-pad"
      textContentType=#oneTimeCode
      autoComplete={RescriptUi.mobileAutocomplete({android: #"sms-otp", ios: #"one-time-code"})}
      onFocus
      onBlur
      maxLength=numberOfDigits
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.inset0,
        Style.Object(
          dict{
            "fontVariant": JsValue.toUnknown(["tabular-nums"]),
            "textAlignVertical": JsValue.toUnknown("center"),
            "letterSpacing": JsValue.toUnknown(24.),
            "fontSize": JsValue.toUnknown(60.),
            "paddingLeft": JsValue.toUnknown(6.),
          },
        ),
        RescriptUi.mobileStyle({
          ios: Style.Object(
            dict{
              "opacity": JsValue.toUnknown(0.02),
              "color": JsValue.toUnknown("transparent"),
            },
          ),
          android: Style.Object(dict{"opacity": JsValue.toUnknown(0.)}),
        }),
      ])}
      caretHidden=ContactDiscoveryUi.isIos
      clearTextOnFocus=true
    />
  </NativePressable>
})

let make = \"OTPInput"
