let normalizeCode = value => value->String.toUpperCase->String.replaceRegExp(/[^A-Z0-9-]/g, "")

let isValidCode = value =>
  switch value {
  | Some(value) =>
    switch Password.checkAndFormatResetCode(value) {
    | Valid(_) => true
    | Invalid => false
    }
  | None => false
  }

type autoComplete = [#off | #"one-time-code" | #"sms-otp"]
type returnKey = [#done | #next | #go | #search | #send | #default]

type props<'result> = {
  testID?: string,
  autoFocus?: bool,
  autoComplete?: autoComplete,
  returnKeyType?: returnKey,
  blurOnSubmit?: bool,
  accessibilityHint?: string,
  editable?: bool,
  isInvalid?: bool,
  value?: string,
  onChangeText?: string => unit,
  onFocus?: NativeEvents.focusEvent => unit,
  onSubmitEditing?: unit => 'result,
}

@react.componentWithProps
let make = (
  {
    ?testID,
    ?autoFocus,
    ?autoComplete,
    ?returnKeyType,
    ?blurOnSubmit,
    ?accessibilityHint,
    ?editable,
    ?isInvalid,
    ?value,
    ?onChangeText,
    ?onFocus,
    ?onSubmitEditing,
  }: props<'result>,
) => {
  let {translate: l} = Lingui.useLingui()
  let handleOnChangeText = value =>
    onChangeText->Option.forEach(callback => callback(normalizeCode(value))->ignore)
  <NativeView>
    <TextFieldUi.Root>
      <TextFieldUi.Icon icon=SvgIconShield.\"Shield_Stroke2_Corner0_Rounded" />
      <TextFieldUi.TokenInput
        ?testID
        ?accessibilityHint
        autoCapitalize=#characters
        autoComplete={autoComplete->Option.getOr(#off)}
        autoCorrect=false
        spellCheck=false
        keyboardType={AppEnv.isAndroid ? #"visible-password" : #"ascii-capable"}
        ?autoFocus
        ?blurOnSubmit
        ?editable
        isInvalid={isInvalid->Option.getOr(false)}
        label={l(Lingui.msgTag`Confirmation code`)}
        ?returnKeyType
        ?value
        onChangeText=handleOnChangeText
        ?onFocus
        ?onSubmitEditing
      />
    </TextFieldUi.Root>
  </NativeView>
}

let \"TokenField" = make
