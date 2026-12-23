module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Ui = RescriptUi
module View = Bindings.NativeView
module Field = AdvancedSearchFieldUi

type props = {
  label: string,
  value: string,
  placeholder: option<string>,
  onChangeText: string => unit,
  onSubmitEditing: option<unit => unit>,
}

let \"ClearableInput" = React.component((props: props) => {
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  <View style={Style.Array([Ui.relative])}>
    <Field.TextRoot>
      <Field.DialogInput
        label={props.label}
        value={props.value}
        placeholder={props.placeholder}
        keyboardAppearance={t.scheme}
        autoCorrect=false
        autoComplete=#off
        autoCapitalize=#none
        style={Style.Array([Field.pr2xl])}
        onChangeText={props.onChangeText}
        onSubmitEditing={props.onSubmitEditing}
      />
    </Field.TextRoot>
    {props.value->String.length > 0
      ? Field.clearButton(
          ~label=l(Lingui.msg({message: "Clear"})),
          ~onClear=() => props.onChangeText(""),
          ~right=8,
        )
      : React.null}
  </View>
})
